import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

/// Singleton database helper for offline SQLite operations
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _database;
  static const String _dbName = 'kathmandu_bus.db';

  /// Initialize and get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Copy pre-populated database from assets to device storage
  Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDir.path, _dbName);

    // Check if database already exists on device
    final exists = await databaseExists(dbPath);

    if (!exists) {
      // Ensure parent directory exists
      try {
        await Directory(dirname(dbPath)).create(recursive: true);
      } catch (_) {
        // Directory might already exist
      }

      // Copy from assets to documents directory
      final ByteData data = await rootBundle.load('assets/$_dbName');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    // Open in read-only mode for safety
    return openDatabase(dbPath, readOnly: true);
  }

  /// Search stops by name for autocomplete (case-insensitive partial match)
  /// Returns up to 20 matching stops ordered alphabetically
  Future<List<Stop>> searchStops(String query) async {
    if (query.trim().isEmpty) return [];

    final db = await database;
    final results = await db.query(
      'stops',
      where: 'name LIKE ?',
      whereArgs: ['%${query.trim()}%'],
      limit: 20,
      orderBy: 'name ASC',
    );

    return results.map((m) => Stop.fromMap(m)).toList();
  }

  /// Get a single stop by its ID
  Future<Stop?> getStopById(int id) async {
    final db = await database;
    final results = await db.query(
      'stops',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return Stop.fromMap(results.first);
  }

  /// Find direct routes between source and destination using O(1) SQL
  /// Uses self-join on route_stops to find routes containing both stops
  // /// where source appears before destination in the sequence order
  // Future<List<Map<String, dynamic>>> findDirectRoutes(
  //     int sourceId,
  //     int destId,
  //     ) async {
  //   final db = await database;
  //
  //   // Optimized self-join query:
  //   // rs1 = source stop info, rs2 = destination stop info
  //   // Join only where both are on the same route and source comes first
  //   final results = await db.rawQuery('''
  //     SELECT
  //       rs1.route_id,
  //       r.name AS route_name,
  //       r.avg_wait_time,
  //       c.name AS company_name,
  //       rs1.sequence_order AS source_seq,
  //       rs2.sequence_order AS dest_seq,
  //       rs1.fare_from_start AS source_fare,
  //       rs2.fare_from_start AS dest_fare,
  //       s1.name AS source_name,
  //       s2.name AS dest_name
  //     FROM route_stops rs1
  //     INNER JOIN route_stops rs2
  //       ON rs1.route_id = rs2.route_id
  //     INNER JOIN routes r
  //       ON rs1.route_id = r.id
  //     INNER JOIN companies c
  //       ON r.company_id = c.id
  //     INNER JOIN stops s1
  //       ON rs1.stop_id = s1.id
  //     INNER JOIN stops s2
  //       ON rs2.stop_id = s2.id
  //     WHERE rs1.stop_id = ?
  //       AND rs2.stop_id = ?
  //       AND rs1.sequence_order < rs2.sequence_order
  //     ORDER BY (rs2.fare_from_start - rs1.fare_from_start) ASC
  //   ''', [sourceId, destId]);
  //
  //   return results;
  // }

  /// Find direct routes between source and destination using O(1) SQL
  /// Handles routes where stops may appear multiple times (loop/return routes)
  Future<List<Map<String, dynamic>>> findDirectRoutes(
      int sourceId,
      int destId,
      ) async {
    final db = await database;

    // Modified query: find ALL valid source→dest pairs, not just first occurrence
    // Key change: Allow multiple occurrences by checking sequence_order directly
    final results = await db.rawQuery('''
    SELECT 
      rs1.route_id,
      r.name AS route_name,
      r.avg_wait_time,
      c.name AS company_name,
      rs1.sequence_order AS source_seq,
      rs2.sequence_order AS dest_seq,
      rs1.fare_from_start AS source_fare,
      rs2.fare_from_start AS dest_fare,
      s1.name AS source_name,
      s2.name AS dest_name,
      rs1.stop_id AS source_stop_id,
      rs2.stop_id AS dest_stop_id
    FROM route_stops rs1
    INNER JOIN route_stops rs2 
      ON rs1.route_id = rs2.route_id
    INNER JOIN routes r 
      ON rs1.route_id = r.id
    INNER JOIN companies c 
      ON r.company_id = c.id
    INNER JOIN stops s1 
      ON rs1.stop_id = s1.id
    INNER JOIN stops s2 
      ON rs2.stop_id = s2.id
    WHERE rs1.stop_id = ? 
      AND rs2.stop_id = ?
      AND rs1.sequence_order < rs2.sequence_order
    ORDER BY rs1.route_id, rs1.sequence_order ASC
  ''', [sourceId, destId]);

    // Deduplicate: keep only the earliest valid journey per route
    final Map<int, Map<String, dynamic>> bestPerRoute = {};

    for (final row in results) {
      final routeId = row['route_id'] as int;

      if (!bestPerRoute.containsKey(routeId)) {
        bestPerRoute[routeId] = row;
      } else {
        // Keep the one with earlier source sequence (first boarding opportunity)
        final existing = bestPerRoute[routeId]!;
        if ((row['source_seq'] as int) < (existing['source_seq'] as int)) {
          bestPerRoute[routeId] = row;
        }
      }
    }

    return bestPerRoute.values.toList()
      ..sort((a, b) => ((b['dest_fare'] as int) - (a['source_fare'] as int))
          .compareTo((b['dest_fare'] as int) - (a['source_fare'] as int)));
  }


  /// Load all static transit data into RAM for RAPTOR algorithm
  /// Called once at app startup to build the in-memory graph
  Future<StaticTransitData> getAllStaticData() async {
    final db = await database;

    // Load all stops into a map keyed by ID
    final stopsData = await db.query('stops');
    final stops = <int, Stop>{};
    for (final m in stopsData) {
      final stop = Stop.fromMap(m);
      stops[stop.id] = stop;
    }

    // Load all routes into a map keyed by ID
    final routesData = await db.query('routes');
    final routes = <int, BusRoute>{};
    for (final m in routesData) {
      final route = BusRoute.fromMap(m);
      routes[route.id] = route;
    }

    // Load all companies into a map keyed by ID
    final companiesData = await db.query('companies');
    final companies = <int, Company>{};
    for (final m in companiesData) {
      final company = Company.fromMap(m);
      companies[company.id] = company;
    }

    // Load all route_stops ordered properly for building RaptRoutes
    final routeStopsData = await db.query(
      'route_stops',
      orderBy: 'route_id, sequence_order',
    );

    // Build RaptRoute structures: route_id -> ordered list of RouteStops
    final Map<int, RaptRoute> raptRoutes = {};
    for (final m in routeStopsData) {
      final rs = RouteStop.fromMap(m);
      raptRoutes.putIfAbsent(
        rs.routeId,
            () => RaptRoute(routeId: rs.routeId, stops: []),
      );
      raptRoutes[rs.routeId]!.stops.add(rs);
    }

    // Build stop-to-routes index: stop_id -> list of route_ids passing through
    final Map<int, List<int>> stopToRoutes = {};
    for (final m in routeStopsData) {
      final stopId = m['stop_id'] as int;
      final routeId = m['route_id'] as int;
      stopToRoutes.putIfAbsent(stopId, () => []);
      // Avoid duplicates (shouldn't happen but safety first)
      if (!stopToRoutes[stopId]!.contains(routeId)) {
        stopToRoutes[stopId]!.add(routeId);
      }
    }

    return StaticTransitData(
      stops: stops,
      routes: routes,
      companies: companies,
      raptRoutes: raptRoutes,
      stopToRoutes: stopToRoutes,
    );
  }

  Future<List<Stop>> getRouteStopsBetween(
      int routeId,
      int fromStopId,
      int toStopId,
      ) async {
    final db = await database;

    // Get ALL occurrences of both stops on this route, ordered by sequence
    final fromResults = await db.query(
      'route_stops',
      where: 'route_id = ? AND stop_id = ?',
      whereArgs: [routeId, fromStopId],
      orderBy: 'sequence_order ASC',
    );

    final toResults = await db.query(
      'route_stops',
      where: 'route_id = ? AND stop_id = ?',
      whereArgs: [routeId, toStopId],
      orderBy: 'sequence_order ASC',
    );

    if (fromResults.isEmpty || toResults.isEmpty) return [];

    // Find the NEAREST valid pair: smallest distance between from and to
    int? bestFromSeq;
    int? bestToSeq;
    int minDistance = 999999;

    for (final fromRow in fromResults) {
      final fromSeq = fromRow['sequence_order'] as int;

      for (final toRow in toResults) {
        final toSeq = toRow['sequence_order'] as int;

        // Only consider if to comes after from
        if (toSeq > fromSeq) {
          final distance = toSeq - fromSeq;

          // Keep track of the nearest pair
          if (distance < minDistance) {
            minDistance = distance;
            bestFromSeq = fromSeq;
            bestToSeq = toSeq;
          }
        }
      }
    }

    // If no valid path found, return empty
    if (bestFromSeq == null || bestToSeq == null) return [];

    // Get all stops between these sequence numbers (inclusive)
    final stopsData = await db.rawQuery('''
    SELECT s.id, s.name, s.lat, s.lng
    FROM route_stops rs
    INNER JOIN stops s ON rs.stop_id = s.id
    WHERE rs.route_id = ?
      AND rs.sequence_order >= ?
      AND rs.sequence_order <= ?
    ORDER BY rs.sequence_order ASC
  ''', [routeId, bestFromSeq, bestToSeq]);

    return stopsData.map((m) => Stop.fromMap(m)).toList();
  }

}

/// Get all occurrences of a stop on a specific route
/// Returns list of RouteStops for the same stopId (handles repeated stops)
List<RouteStop> getAllStopOccurrences(RaptRoute route, int stopId) {
  return route.stops.where((rs) => rs.stopId == stopId).toList();
}

/// Optimized route structure for RAPTOR algorithm
/// Contains ordered stops for efficient traversal
// class RaptRoute {
//   final int routeId;
//   final List<RouteStop> stops; // Ordered by sequence_order
//
//   RaptRoute({required this.routeId, required this.stops});
//
//   /// Get RouteStop info for a given stop ID (if this route serves it)
//   RouteStop? getStopInfo(int stopId) {
//     for (final rs in stops) {
//       if (rs.stopId == stopId) return rs;
//     }
//     return null;
//   }
//
//   /// Get all stops reachable AFTER boarding at the given stop
//   /// Returns empty list if stop not found or is the last stop
//   List<RouteStop> getStopsAfter(int stopId) {
//     final idx = stops.indexWhere((rs) => rs.stopId == stopId);
//     if (idx < 0 || idx >= stops.length - 1) return [];
//     return stops.sublist(idx + 1);
//   }
//
//   /// Check if this route can travel from stopA to stopB (in that direction)
//   bool canTravel(int fromStopId, int toStopId) {
//     int? fromSeq, toSeq;
//     for (final rs in stops) {
//       if (rs.stopId == fromStopId) fromSeq = rs.sequenceOrder;
//       if (rs.stopId == toStopId) toSeq = rs.sequenceOrder;
//     }
//     if (fromSeq == null || toSeq == null) return false;
//     return fromSeq < toSeq;
//   }
// }

/// Optimized route structure for RAPTOR algorithm
/// Contains ordered stops for efficient traversal
class RaptRoute {
  final int routeId;
  final List<RouteStop> stops; // Ordered by sequence_order

  RaptRoute({required this.routeId, required this.stops});

  /// Get ALL occurrences of a stop (handles repeated stops in loop routes)
  List<RouteStop> getAllStopOccurrences(int stopId) {
    return stops.where((rs) => rs.stopId == stopId).toList();
  }

  /// Get FIRST occurrence of a stop (legacy compatibility)
  RouteStop? getStopInfo(int stopId) {
    for (final rs in stops) {
      if (rs.stopId == stopId) return rs;
    }
    return null;
  }

  /// Get all stops reachable AFTER boarding at ANY occurrence of the given stop
  /// Returns the earliest reachable stops (handles repeated stops)
  List<RouteStop> getStopsAfter(int stopId) {
    final occurrences = getAllStopOccurrences(stopId);
    if (occurrences.isEmpty) return [];

    // Start from the FIRST occurrence (earliest boarding)
    final firstOccurrence = occurrences.first;
    final idx = stops.indexOf(firstOccurrence);

    if (idx < 0 || idx >= stops.length - 1) return [];
    return stops.sublist(idx + 1);
  }

  /// Check if this route can travel from stopA to stopB (in that direction)
  /// Considers ALL occurrences of both stops
  bool canTravel(int fromStopId, int toStopId) {
    final fromOccurrences = getAllStopOccurrences(fromStopId);
    final toOccurrences = getAllStopOccurrences(toStopId);

    if (fromOccurrences.isEmpty || toOccurrences.isEmpty) return false;

    // Check if ANY from→to pair is valid (from comes before to)
    for (final from in fromOccurrences) {
      for (final to in toOccurrences) {
        if (from.sequenceOrder < to.sequenceOrder) return true;
      }
    }
    return false;
  }

  /// Find the earliest valid transfer opportunity from stopA to stopB
  /// Returns (fromStop, toStop) pair or null if no valid path
  (RouteStop, RouteStop)? getEarliestTransfer(int fromStopId, int toStopId) {
    final fromOccurrences = getAllStopOccurrences(fromStopId);
    final toOccurrences = getAllStopOccurrences(toStopId);

    if (fromOccurrences.isEmpty || toOccurrences.isEmpty) return null;

    RouteStop? bestFrom;
    RouteStop? bestTo;

    // Find the earliest valid from→to combination
    for (final from in fromOccurrences) {
      for (final to in toOccurrences) {
        if (from.sequenceOrder < to.sequenceOrder) {
          if (bestFrom == null || from.sequenceOrder < bestFrom.sequenceOrder) {
            bestFrom = from;
            bestTo = to;
          }
        }
      }
    }

    return (bestFrom != null && bestTo != null) ? (bestFrom, bestTo) : null;
  }
}


/// Container for all static transit data loaded into RAM
class StaticTransitData {
  final Map<int, Stop> stops;
  final Map<int, BusRoute> routes;
  final Map<int, Company> companies;
  final Map<int, RaptRoute> raptRoutes;
  final Map<int, List<int>> stopToRoutes; // stop_id -> [route_ids]

  const StaticTransitData({
    required this.stops,
    required this.routes,
    required this.companies,
    required this.raptRoutes,
    required this.stopToRoutes,
  });

  /// Get routes serving a particular stop
  Set<int> getRoutesAtStop(int stopId) {
    return (stopToRoutes[stopId] ?? []).toSet();
  }
}