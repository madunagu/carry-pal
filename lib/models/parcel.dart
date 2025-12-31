class Parcel {
  final String id;
  final String trackingId;
  final String senderName;
  final String recipientName;
  final String recipientAddress;
  final String recipientPhone;
  final ParcelSize size;
  final ParcelStatus status;
  final DateTime? deliveryTimeWindow;
  final bool isUrgent;
  final DeliveryType deliveryType;
  final String? batchId;
  final String? description;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final double? cost;
  final double? batchSavings;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final String? driverImageUrl;

  Parcel({
    required this.id,
    required this.trackingId,
    required this.senderName,
    required this.recipientName,
    required this.recipientAddress,
    required this.recipientPhone,
    required this.size,
    required this.status,
    this.deliveryTimeWindow,
    this.isUrgent = false,
    this.deliveryType = DeliveryType.standard,
    this.batchId,
    this.description,
    this.latitude,
    this.longitude,
    required this.createdAt,
    this.cost,
    this.batchSavings,
    this.driverId,
    this.driverName,
    this.driverPhone,
    this.driverImageUrl,
  });
}

enum ParcelSize {
  small,
  medium,
  large,
  xlarge,
}

enum DeliveryType {
  standard,
  express,
  priority,
}

enum ParcelStatus {
  pending,
  batched,
  pickedUp,
  inTransit,
  delivered,
  delayed,
}

extension ParcelStatusExtension on ParcelStatus {
  String get displayName {
    switch (this) {
      case ParcelStatus.pending:
        return 'Pending';
      case ParcelStatus.batched:
        return 'Batched';
      case ParcelStatus.pickedUp:
        return 'Picked Up';
      case ParcelStatus.inTransit:
        return 'In Transit';
      case ParcelStatus.delivered:
        return 'Delivered';
      case ParcelStatus.delayed:
        return 'Delayed';
    }
  }
}

