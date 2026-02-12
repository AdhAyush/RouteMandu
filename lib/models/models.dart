import 'dart:math' as math;

/// Data models for Kathmandu Bus Routing System

/// Represents a bus stop in Kathmandu
class Stop {
  final int id;
  final String name;
  final double lat;
  final double lng;

  const Stop({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  factory Stop.fromMap(Map<String, dynamic> map) => Stop(
    id: map['id'] as int,
    name: map['name'] as String,
    lat: (map['lat'] as num).toDouble(),
    lng: (map['lng'] as num).toDouble(),
  );

  @override
  String toString() => 'Stop(id: $id, name: $name)';
}

/// Represents a bus route operated by a company
class BusRoute {
  final int id;
  final int companyId;
  final String name;
  final int avgWaitTime; // in minutes

  const BusRoute({
    required this.id,
    required this.companyId,
    required this.name,
    required this.avgWaitTime,
  });

  factory BusRoute.fromMap(Map<String, dynamic> map) => BusRoute(
    id: map['id'] as int,
    companyId: map['company_id'] as int,
    name: map['name'] as String,
    avgWaitTime: map['avg_wait_time'] as int? ?? 15,
  );
}

/// Represents a stop within a route with ordering and fare info
class RouteStop {
  final int routeId;
  final int stopId;
  final int sequenceOrder;
  final int fareFromStart;

  const RouteStop({
    required this.routeId,
    required this.stopId,
    required this.sequenceOrder,
    required this.fareFromStart,
  });

  factory RouteStop.fromMap(Map<String, dynamic> map) => RouteStop(
    routeId: map['route_id'] as int,
    stopId: map['stop_id'] as int,
    sequenceOrder: map['sequence_order'] as int,
    fareFromStart: map['fare_from_start'] as int,
  );
}

/// Represents a bus company
class Company {
  final int id;
  final String name;
  final String? contactInfo;

  const Company({
    required this.id,
    required this.name,
    this.contactInfo,
  });

  factory Company.fromMap(Map<String, dynamic> map) => Company(
    id: map['id'] as int,
    name: map['name'] as String,
    contactInfo: map['contact_info'] as String?,
  );
}

/// A single leg of a journey (one bus ride)
class JourneyLeg {
  final int routeId;
  final String routeName;
  final String companyName;
  final int fromStopId;
  final String fromStopName;
  final int toStopId;
  final String toStopName;
  final int fare;
  final int estimatedTime; // minutes including wait time

  const JourneyLeg({
    required this.routeId,
    required this.routeName,
    required this.companyName,
    required this.fromStopId,
    required this.fromStopName,
    required this.toStopId,
    required this.toStopName,
    required this.fare,
    required this.estimatedTime,
  });
}

/// Complete journey result from RAPTOR algorithm
class JourneyResult {
  final List<JourneyLeg> legs;
  final int totalFare;
  final int totalTime; // minutes
  final int transfers;
  final double totalDistance; // in kilometers

  const JourneyResult({
    required this.legs,
    required this.totalFare,
    required this.totalTime,
    required this.transfers,
    required this.totalDistance,
  });

  /// Human-readable transfer label
  String get transferLabel {
    if (transfers == 0) return 'Direct';
    if (transfers == 1) return '1 Transit';
    return '$transfers Transits';
  }
}

/// Helper class for distance calculations using Haversine formula
class DistanceCalculator {
  /// Calculate distance between two points using Haversine formula
  /// Returns distance in kilometers
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadiusKm = 6371.0;

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) * math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180;
  }
}