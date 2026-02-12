import '../models/models.dart';
import 'database_helper.dart';
import '../models/models.dart';
import '../services/database_helper.dart';
import '../services/raptor_router.dart';
import 'package:flutter/foundation.dart';

/// RAPTOR (Round-Based Public Transit Routing) Algorithm Implementation
///
/// Modified for Kathmandu bus network with maximum 2 transfers.
/// Optimized for mobile: uses in-memory graph instead of recursive SQL.
///
/// Key optimizations:
/// - Direct routes use O(1) SQL via self-join
/// - Transfer routes use Set.intersection for connectivity checks
/// - All transit data pre-loaded into RAM at startup
/// - Distance-based sorting for better route recommendations
class RaptorRouter {
  final StaticTransitData data;
  final DatabaseHelper dbHelper;

  RaptorRouter({required this.data, required this.dbHelper});

  /// Main entry point: find all possible routes from source to destination
  /// Returns results sorted by: Direct routes first (by distance), then 1-transfer, then 2-transfer
  Future<List<JourneyResult>> findRoutes(int sourceId, int destId) async {
    final results = <JourneyResult>[];

    // ========================================
    // Priority 1: Direct routes (O(1) SQL)
    // ========================================
    final directRoutes = await _findDirectRoutes(sourceId, destId);
    results.addAll(directRoutes);

    // ========================================
    // Priority 2: 1-transfer routes (RAPTOR Round 1)
    // Source →(Bus1)→ T1 →(Bus2)→ Dest
    // ========================================
    final oneTransfer = await _findOneTransferRoutes(sourceId, destId);
    results.addAll(oneTransfer);

    // ========================================
    // Priority 3: 2-transfer routes (RAPTOR Round 2)
    // Source →(Bus1)→ T1 →(Bus2)→ T2 →(Bus3)→ Dest
    // ========================================
    final twoTransfer = await _findTwoTransferRoutes(sourceId, destId);
    results.addAll(twoTransfer);

    // Sort by transfer count first, then by distance (shortest first)
    results.sort((a, b) {
      // First priority: Number of transfers (0 < 1 < 2)
      final transferCmp = a.transfers.compareTo(b.transfers);
      if (transferCmp != 0) return transferCmp;

      // Second priority: Total distance (shorter is better)
      return a.totalDistance.compareTo(b.totalDistance);
    });

    // Remove duplicate route sequences
    return _deduplicateResults(results);
  }

  /// Calculate total distance for a journey by summing all intermediate stops
  Future<double> _calculateJourneyDistance(List<JourneyLeg> legs) async {
    double totalDistance = 0.0;

    for (final leg in legs) {
      // Get all stops between source and destination for this leg
      final stops = await dbHelper.getRouteStopsBetween(
        leg.routeId,
        leg.fromStopId,
        leg.toStopId,
      );

      // Calculate cumulative distance between consecutive stops
      for (int i = 0; i < stops.length - 1; i++) {
        final stop1 = stops[i];
        final stop2 = stops[i + 1];

        final distance = DistanceCalculator.calculateDistance(
          stop1.lat,
          stop1.lng,
          stop2.lat,
          stop2.lng,
        );

        totalDistance += distance;
      }
    }

    return totalDistance;
  }

  /// Find direct routes using optimized SQL query
  Future<List<JourneyResult>> _findDirectRoutes(
      int sourceId,
      int destId,
      ) async {
    final directData = await dbHelper.findDirectRoutes(sourceId, destId);
    final results = <JourneyResult>[];

    for (final row in directData) {
      final fare = _calculateFare(
        row['source_fare'] as int,
        row['dest_fare'] as int,
      );
      final waitTime = row['avg_wait_time'] as int;

      // Estimate travel time: ~2 minutes per stop (configurable)
      final stopCount = (row['dest_seq'] as int) - (row['source_seq'] as int);
      final travelTime = stopCount * 2;

      final leg = JourneyLeg(
        routeId: row['route_id'] as int,
        routeName: row['route_name'] as String,
        companyName: row['company_name'] as String,
        fromStopId: sourceId,
        fromStopName: row['source_name'] as String,
        toStopId: destId,
        toStopName: row['dest_name'] as String,
        fare: fare,
        estimatedTime: waitTime + travelTime,
      );

      // Calculate actual distance for this route
      final distance = await _calculateJourneyDistance([leg]);

      results.add(JourneyResult(
        legs: [leg],
        totalFare: fare,
        totalTime: waitTime + travelTime,
        transfers: 0,
        totalDistance: distance,
      ));
    }

    return results;
  }

  /// RAPTOR Round 1: Find all 1-transfer routes
  /// Enhanced to handle repeated stops and prevent duplicate bus pairs
  Future<List<JourneyResult>> _findOneTransferRoutes(int sourceId, int destId) async {
    final results = <JourneyResult>[];

    final sourceRoutes = data.stopToRoutes[sourceId] ?? [];
    if (sourceRoutes.isEmpty) return results;

    final destRoutesSet = data.getRoutesAtStop(destId);
    if (destRoutesSet.isEmpty) return results;

    // Track which (bus1, bus2) pairs we've already processed
    final processedPairs = <String>{};

    // Track how many results we've added per transfer stop
    final Map<int, int> resultsPerTransferStop = {};
    const int maxResultsPerTransferStop = 2; // Only show 2 routes per transfer stop

    for (final routeId1 in sourceRoutes) {
      final route1 = data.raptRoutes[routeId1];
      if (route1 == null) continue;

      // Get ALL occurrences of source stop
      final sourceOccurrences = route1.getAllStopOccurrences(sourceId);
      if (sourceOccurrences.isEmpty) continue;

      // Use FIRST occurrence (earliest boarding)
      final sourceInfo = sourceOccurrences.first;

      // Get all reachable stops after source
      final reachableStops = route1.getStopsAfter(sourceId);

      // Track best transfer for each connecting bus
      final Map<int, RouteStop> bestTransferPerBus2 = {};

      // Find optimal transfer for each bus2
      for (final t1Stop in reachableStops) {
        final t1RoutesSet = data.getRoutesAtStop(t1Stop.stopId);
        final connectingRoutes = t1RoutesSet.intersection(destRoutesSet);

        for (final routeId2 in connectingRoutes) {
          if (routeId2 == routeId1) continue; // Skip same route

          // Keep only the EARLIEST transfer stop for this bus pair
          if (!bestTransferPerBus2.containsKey(routeId2)) {
            bestTransferPerBus2[routeId2] = t1Stop;
          }
        }
      }

      // Now process only the best transfer for each bus2
      for (final entry in bestTransferPerBus2.entries) {
        final routeId2 = entry.key;
        final t1Stop = entry.value;

        // Check if we've already processed this bus pair
        final pairKey = '$routeId1-$routeId2';
        if (processedPairs.contains(pairKey)) continue;
        processedPairs.add(pairKey);

        // Check if we've already added enough results for this transfer stop
        final currentCount = resultsPerTransferStop[t1Stop.stopId] ?? 0;
        if (currentCount >= maxResultsPerTransferStop) {
          continue;
        }

        final route2 = data.raptRoutes[routeId2];
        if (route2 == null) continue;

        // Get transfer info on second leg using new method
        final transferPair = route2.getEarliestTransfer(t1Stop.stopId, destId);
        if (transferPair == null) continue;

        final (t1InfoLeg2, destInfo) = transferPair;

        // Build the journey
        final journey = await _buildTwoLegJourney(
          routeId1: routeId1,
          sourceId: sourceId,
          sourceInfo: sourceInfo,
          t1StopId: t1Stop.stopId,
          t1InfoLeg1: t1Stop,
          routeId2: routeId2,
          t1InfoLeg2: t1InfoLeg2,
          destId: destId,
          destInfo: destInfo,
        );

        if (journey != null) {
          results.add(journey);
          resultsPerTransferStop[t1Stop.stopId] = currentCount + 1;
        }
      }
    }

    return results;
  }

  /// RAPTOR Round 2: Find all 2-transfer routes
  /// Enhanced to handle repeated stops and prevent duplicate bus combinations
  Future<List<JourneyResult>> _findTwoTransferRoutes(int sourceId, int destId) async {
    final results = <JourneyResult>[];

    final sourceRoutes = data.stopToRoutes[sourceId] ?? [];
    final destRoutesSet = data.getRoutesAtStop(destId);
    if (sourceRoutes.isEmpty || destRoutesSet.isEmpty) return results;

    // Track (bus1, bus2, bus3) combinations
    final processedTriples = <String>{};

    for (final routeId1 in sourceRoutes) {
      final route1 = data.raptRoutes[routeId1];
      if (route1 == null) continue;

      final sourceOccurrences = route1.getAllStopOccurrences(sourceId);
      if (sourceOccurrences.isEmpty) continue;

      final sourceInfo = sourceOccurrences.first;
      final t1Candidates = route1.getStopsAfter(sourceId);

      // Track best T1 for each bus2
      final Map<int, RouteStop> bestT1PerBus2 = {};

      for (final t1Stop in t1Candidates) {
        final t1Routes = data.stopToRoutes[t1Stop.stopId] ?? [];

        for (final routeId2 in t1Routes) {
          if (routeId2 == routeId1) continue;

          if (!bestT1PerBus2.containsKey(routeId2)) {
            bestT1PerBus2[routeId2] = t1Stop;
          }
        }
      }

      // Process each bus2 with its best T1
      for (final entry in bestT1PerBus2.entries) {
        final routeId2 = entry.key;
        final t1Stop = entry.value;

        final route2 = data.raptRoutes[routeId2];
        if (route2 == null) continue;

        final t1Pair = route2.getEarliestTransfer(t1Stop.stopId, destId);
        if (t1Pair == null) continue;

        final t1InfoLeg2 = t1Pair.$1;

        // Get reachable stops on bus2
        final t2Candidates = route2.getStopsAfter(t1Stop.stopId);

        // Track best T2 for each bus3
        final Map<int, RouteStop> bestT2PerBus3 = {};

        for (final t2Stop in t2Candidates) {
          final t2RoutesSet = data.getRoutesAtStop(t2Stop.stopId);
          final connectingRoutes = t2RoutesSet.intersection(destRoutesSet);

          for (final routeId3 in connectingRoutes) {
            if (routeId3 == routeId2) continue;

            if (!bestT2PerBus3.containsKey(routeId3)) {
              bestT2PerBus3[routeId3] = t2Stop;
            }
          }
        }

        // Process each bus3 with its best T2
        for (final entry2 in bestT2PerBus3.entries) {
          final routeId3 = entry2.key;
          final t2Stop = entry2.value;

          // Check triple uniqueness
          final tripleKey = '$routeId1-$routeId2-$routeId3';
          if (processedTriples.contains(tripleKey)) continue;
          processedTriples.add(tripleKey);

          final route3 = data.raptRoutes[routeId3];
          if (route3 == null) continue;

          final destPair = route3.getEarliestTransfer(t2Stop.stopId, destId);
          if (destPair == null) continue;

          final (t2InfoLeg3, destInfo) = destPair;

          final journey = await _buildThreeLegJourney(
            routeId1: routeId1,
            sourceId: sourceId,
            sourceInfo: sourceInfo,
            t1StopId: t1Stop.stopId,
            t1InfoLeg1: t1Stop,
            routeId2: routeId2,
            t1InfoLeg2: t1InfoLeg2,
            t2StopId: t2Stop.stopId,
            t2InfoLeg2: t2Stop,
            routeId3: routeId3,
            t2InfoLeg3: t2InfoLeg3,
            destId: destId,
            destInfo: destInfo,
          );

          if (journey != null) results.add(journey);
        }
      }
    }

    return results;
  }

  /// Construct a 2-leg journey (1 transfer)
  Future<JourneyResult?> _buildTwoLegJourney({
    required int routeId1,
    required int sourceId,
    required RouteStop sourceInfo,
    required int t1StopId,
    required RouteStop t1InfoLeg1,
    required int routeId2,
    required RouteStop t1InfoLeg2,
    required int destId,
    required RouteStop destInfo,
  }) async {
    // Get route and company info
    final route1 = data.routes[routeId1];
    final route2 = data.routes[routeId2];
    if (route1 == null || route2 == null) return null;

    final company1 = data.companies[route1.companyId];
    final company2 = data.companies[route2.companyId];
    if (company1 == null || company2 == null) return null;

    // Get stop names
    final sourceName = data.stops[sourceId]?.name ?? 'Unknown';
    final t1Name = data.stops[t1StopId]?.name ?? 'Unknown';
    final destName = data.stops[destId]?.name ?? 'Unknown';

    // Calculate fares for each leg
    final fare1 = _calculateFare(
      sourceInfo.fareFromStart,
      t1InfoLeg1.fareFromStart,
    );
    final fare2 = _calculateFare(
      t1InfoLeg2.fareFromStart,
      destInfo.fareFromStart,
    );

    // Calculate times (wait + travel)
    final stops1 = t1InfoLeg1.sequenceOrder - sourceInfo.sequenceOrder;
    final stops2 = destInfo.sequenceOrder - t1InfoLeg2.sequenceOrder;
    final time1 = route1.avgWaitTime + (stops1 * 2);
    final time2 = route2.avgWaitTime + (stops2 * 2);

    final leg1 = JourneyLeg(
      routeId: routeId1,
      routeName: route1.name,
      companyName: company1.name,
      fromStopId: sourceId,
      fromStopName: sourceName,
      toStopId: t1StopId,
      toStopName: t1Name,
      fare: fare1,
      estimatedTime: time1,
    );

    final leg2 = JourneyLeg(
      routeId: routeId2,
      routeName: route2.name,
      companyName: company2.name,
      fromStopId: t1StopId,
      fromStopName: t1Name,
      toStopId: destId,
      toStopName: destName,
      fare: fare2,
      estimatedTime: time2,
    );

    // Calculate total distance
    final distance = await _calculateJourneyDistance([leg1, leg2]);

    return JourneyResult(
      legs: [leg1, leg2],
      totalFare: fare1 + fare2,
      totalTime: time1 + time2,
      transfers: 1,
      totalDistance: distance,
    );
  }

  /// Construct a 3-leg journey (2 transfers)
  Future<JourneyResult?> _buildThreeLegJourney({
    required int routeId1,
    required int sourceId,
    required RouteStop sourceInfo,
    required int t1StopId,
    required RouteStop t1InfoLeg1,
    required int routeId2,
    required RouteStop t1InfoLeg2,
    required int t2StopId,
    required RouteStop t2InfoLeg2,
    required int routeId3,
    required RouteStop t2InfoLeg3,
    required int destId,
    required RouteStop destInfo,
  }) async {
    // Get route and company info
    final route1 = data.routes[routeId1];
    final route2 = data.routes[routeId2];
    final route3 = data.routes[routeId3];
    if (route1 == null || route2 == null || route3 == null) return null;

    final company1 = data.companies[route1.companyId];
    final company2 = data.companies[route2.companyId];
    final company3 = data.companies[route3.companyId];
    if (company1 == null || company2 == null || company3 == null) return null;

    // Get stop names
    final sourceName = data.stops[sourceId]?.name ?? 'Unknown';
    final t1Name = data.stops[t1StopId]?.name ?? 'Unknown';
    final t2Name = data.stops[t2StopId]?.name ?? 'Unknown';
    final destName = data.stops[destId]?.name ?? 'Unknown';

    // Calculate fares
    final fare1 = _calculateFare(
      sourceInfo.fareFromStart,
      t1InfoLeg1.fareFromStart,
    );
    final fare2 = _calculateFare(
      t1InfoLeg2.fareFromStart,
      t2InfoLeg2.fareFromStart,
    );
    final fare3 = _calculateFare(
      t2InfoLeg3.fareFromStart,
      destInfo.fareFromStart,
    );

    // Calculate times
    final stops1 = t1InfoLeg1.sequenceOrder - sourceInfo.sequenceOrder;
    final stops2 = t2InfoLeg2.sequenceOrder - t1InfoLeg2.sequenceOrder;
    final stops3 = destInfo.sequenceOrder - t2InfoLeg3.sequenceOrder;
    final time1 = route1.avgWaitTime + (stops1 * 2);
    final time2 = route2.avgWaitTime + (stops2 * 2);
    final time3 = route3.avgWaitTime + (stops3 * 2);

    final leg1 = JourneyLeg(
      routeId: routeId1,
      routeName: route1.name,
      companyName: company1.name,
      fromStopId: sourceId,
      fromStopName: sourceName,
      toStopId: t1StopId,
      toStopName: t1Name,
      fare: fare1,
      estimatedTime: time1,
    );

    final leg2 = JourneyLeg(
      routeId: routeId2,
      routeName: route2.name,
      companyName: company2.name,
      fromStopId: t1StopId,
      fromStopName: t1Name,
      toStopId: t2StopId,
      toStopName: t2Name,
      fare: fare2,
      estimatedTime: time2,
    );

    final leg3 = JourneyLeg(
      routeId: routeId3,
      routeName: route3.name,
      companyName: company3.name,
      fromStopId: t2StopId,
      fromStopName: t2Name,
      toStopId: destId,
      toStopName: destName,
      fare: fare3,
      estimatedTime: time3,
    );

    // Calculate total distance
    final distance = await _calculateJourneyDistance([leg1, leg2, leg3]);

    return JourneyResult(
      legs: [leg1, leg2, leg3],
      totalFare: fare1 + fare2 + fare3,
      totalTime: time1 + time2 + time3,
      transfers: 2,
      totalDistance: distance,
    );
  }

  /// Calculate fare between two stops with minimum Rs. 20
  int _calculateFare(int fareA, int fareB) {
    final diff = (fareB - fareA).abs();
    return diff < 20 ? 20 : diff;
  }

  /// Remove duplicate journey results based on route sequence
  List<JourneyResult> _deduplicateResults(List<JourneyResult> results) {
    final seen = <String>{};
    final unique = <JourneyResult>[];

    for (final r in results) {
      // Create unique key from route sequence
      final key = r.legs
          .map((l) => '${l.routeId}:${l.fromStopId}-${l.toStopId}')
          .join('|');
      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(r);
      }
    }

    return unique;
  }
}