import 'parcel.dart';

class Batch {
  final String id;
  final List<Parcel> parcels;
  final DateTime createdAt;
  final double totalSavings;
  final BatchStatus status;

  Batch({
    required this.id,
    required this.parcels,
    required this.createdAt,
    required this.totalSavings,
    required this.status,
  });
}

enum BatchStatus {
  pending,
  confirmed,
  assigned,
  completed,
}

