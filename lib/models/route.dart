import 'parcel.dart';

class Route {
  final String id;
  final String driverId;
  final String driverName;
  final List<RouteStop> stops;
  final double totalDistance;
  final int totalParcels;
  final DateTime estimatedStartTime;
  final DateTime estimatedEndTime;
  final RouteStatus status;

  Route({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.stops,
    required this.totalDistance,
    required this.totalParcels,
    required this.estimatedStartTime,
    required this.estimatedEndTime,
    required this.status,
  });
}

class RouteStop {
  final String id;
  final double latitude;
  final double longitude;
  final String address;
  final List<Parcel> parcels;
  final int stopNumber;
  final DateTime? estimatedArrival;
  final StopStatus status;

  RouteStop({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.parcels,
    required this.stopNumber,
    this.estimatedArrival,
    required this.status,
  });
}

enum RouteStatus {
  planned,
  active,
  completed,
  cancelled,
}

enum StopStatus {
  pending,
  arrived,
  completed,
}

