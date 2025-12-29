import '../models/parcel.dart';
import '../models/route.dart';
import '../models/batch.dart';
import '../models/user.dart';

class MockData {
  static final List<Parcel> mockParcels = [
    Parcel(
      id: 'P001',
      trackingId: 'CP123456789',
      senderName: 'John Doe',
      recipientName: 'Jane Smith',
      recipientAddress: '123 Main St, City',
      recipientPhone: '+1234567890',
      size: ParcelSize.medium,
      status: ParcelStatus.batched,
      isUrgent: false,
      deliveryType: DeliveryType.standard,
      batchId: 'B001',
      latitude: 37.7749,
      longitude: -122.4194,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      cost: 15.00,
      batchSavings: 5.00,
      driverId: 'D001',
      driverName: 'Mike Driver',
      driverPhone: '+1234567899',
    ),
    Parcel(
      id: 'P002',
      trackingId: 'CP123456790',
      senderName: 'Alice Johnson',
      recipientName: 'Bob Williams',
      recipientAddress: '456 Oak Ave, City',
      recipientPhone: '+1234567891',
      size: ParcelSize.small,
      status: ParcelStatus.pending,
      isUrgent: true,
      deliveryType: DeliveryType.priority,
      latitude: 37.7849,
      longitude: -122.4094,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      cost: 12.00,
    ),
    Parcel(
      id: 'P003',
      trackingId: 'CP123456791',
      senderName: 'Charlie Brown',
      recipientName: 'Diana Prince',
      recipientAddress: '789 Pine Rd, City',
      recipientPhone: '+1234567892',
      size: ParcelSize.large,
      status: ParcelStatus.batched,
      isUrgent: false,
      deliveryType: DeliveryType.standard,
      batchId: 'B001',
      latitude: 37.7649,
      longitude: -122.4294,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      cost: 25.00,
      batchSavings: 8.00,
      driverId: 'D001',
      driverName: 'Mike Driver',
      driverPhone: '+1234567899',
      driverImageUrl: null,
    ),
    Parcel(
      id: 'P004',
      trackingId: 'CP123456792',
      senderName: 'Emma Watson',
      recipientName: 'Frank Miller',
      recipientAddress: '321 Elm St, City',
      recipientPhone: '+1234567893',
      size: ParcelSize.medium,
      status: ParcelStatus.inTransit,
      isUrgent: false,
      deliveryType: DeliveryType.express,
      batchId: 'B002',
      latitude: 37.7549,
      longitude: -122.4394,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      cost: 18.00,
      batchSavings: 6.00,
      driverId: 'D002',
      driverName: 'Sarah Driver',
      driverPhone: '+1234567898',
      driverImageUrl: null,
    ),
  ];

  static final List<Route> mockRoutes = [
    Route(
      id: 'R001',
      driverId: 'D001',
      driverName: 'Mike Driver',
      stops: [
        RouteStop(
          id: 'S001',
          latitude: 37.7749,
          longitude: -122.4194,
          address: '123 Main St, City',
          parcels: [mockParcels[0], mockParcels[2]],
          stopNumber: 1,
          estimatedArrival: DateTime.now().add(const Duration(minutes: 15)),
          status: StopStatus.pending,
        ),
        RouteStop(
          id: 'S002',
          latitude: 37.7849,
          longitude: -122.4094,
          address: '456 Oak Ave, City',
          parcels: [mockParcels[1]],
          stopNumber: 2,
          estimatedArrival: DateTime.now().add(const Duration(minutes: 35)),
          status: StopStatus.pending,
        ),
      ],
      totalDistance: 12.5,
      totalParcels: 3,
      estimatedStartTime: DateTime.now(),
      estimatedEndTime: DateTime.now().add(const Duration(hours: 2)),
      status: RouteStatus.active,
    ),
  ];

  static final List<Batch> mockBatches = [
    Batch(
      id: 'B001',
      parcels: [mockParcels[0], mockParcels[2]],
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      totalSavings: 13.00,
      status: BatchStatus.confirmed,
    ),
    Batch(
      id: 'B002',
      parcels: [mockParcels[3]],
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      totalSavings: 6.00,
      status: BatchStatus.assigned,
    ),
  ];

  static final User mockCustomer = User(
    id: 'U001',
    name: 'John Doe',
    email: 'john@example.com',
    phone: '+1234567890',
    type: UserType.customer,
  );

  static final User mockDriver = User(
    id: 'D001',
    name: 'Mike Driver',
    email: 'mike@example.com',
    phone: '+1234567899',
    type: UserType.driver,
  );
}

