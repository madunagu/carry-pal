import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user.dart';
import '../models/parcel.dart';
import '../models/route.dart';
import '../data/mock_data.dart';
import '../widgets/parcel_card.dart';
import '../widgets/profile_image.dart';
import '../services/auth_service.dart';
import 'parcel_booking_screen.dart';
import 'parcel_details_screen.dart';
import 'route_preview_screen.dart';
import 'profile_screen.dart';
import 'driver_live_map_screen.dart';
import 'pickup_timeline_screen.dart';
import 'notifications_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserType userType;

  const HomeScreen({super.key, required this.userType});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  User? _currentUser;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    final user = await AuthService.getCurrentUser();
    setState(() {
      _isLoggedIn = isLoggedIn;
      _currentUser = user;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = widget.userType == UserType.customer;
    final isDriver = widget.userType == UserType.driver;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCustomer ? 'My Deliveries' : 'My Routes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
          // Profile/Login Button
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _isLoggedIn && _currentUser != null
                ? GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfileScreen(
                            user: _currentUser,
                            balance: 125.50, // Mock balance
                          ),
                        ),
                      ).then((_) => _checkAuthStatus());
                    },
                    child: Row(
                      children: [
                        ProfileImage(
                          imageUrl: _currentUser!.avatarUrl,
                          name: _currentUser!.name,
                          size: 32,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currentUser!.name.split(' ').first,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : TextButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                      _checkAuthStatus();
                    },
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Login'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryGreen,
                    ),
                  ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search parcels, addresses...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppTheme.surface,
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),
        ),
      ),
      body: _selectedIndex == 0
          ? _buildHomeContent(isCustomer, isDriver)
          : _selectedIndex == 1
              ? _buildHistoryContent(isCustomer, isDriver)
              : const ProfileScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: AppTheme.textSecondary,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(isCustomer ? Icons.history : Icons.route),
            label: isCustomer ? 'History' : 'Routes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: isCustomer
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ParcelBookingScreen(),
                  ),
                );
              },
              backgroundColor: AppTheme.primaryGreen,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildHomeContent(bool isCustomer, bool isDriver) {
    if (isCustomer) {
      return _buildCustomerHome();
    } else if (isDriver) {
      return _buildDriverHome();
    }
    return const SizedBox();
  }

  Widget _buildCustomerHome() {
    final activeParcels = MockData.mockParcels
        .where((p) => p.status != ParcelStatus.delivered)
        .toList();
    final pendingParcels = activeParcels
        .where((p) => p.status == ParcelStatus.pending)
        .toList();
    final batchedParcels = activeParcels
        .where((p) => p.status == ParcelStatus.batched)
        .toList();

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh data
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Active',
                      activeParcels.length.toString(),
                      AppTheme.primaryBlue,
                      Icons.inventory_2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Batched',
                      batchedParcels.length.toString(),
                      AppTheme.primaryGreen,
                      Icons.check_circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Pending',
                      pendingParcels.length.toString(),
                      AppTheme.statusPending,
                      Icons.pending,
                    ),
                  ),
                ],
              ),
            ),
            // Pending Parcels Section
            if (pendingParcels.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Pending Batching',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              ...pendingParcels.map(
                (parcel) => ParcelCard(
                  parcel: parcel,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ParcelDetailsScreen(parcel: parcel),
                      ),
                    );
                  },
                ),
              ),
            ],
            // Batched Parcels Section
            if (batchedParcels.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Batched Deliveries',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...batchedParcels.map(
                (parcel) => ParcelCard(
                  parcel: parcel,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ParcelDetailsScreen(parcel: parcel),
                      ),
                    );
                  },
                ),
              ),
            ],
            // In Transit Parcels
            if (activeParcels.any((p) => p.status == ParcelStatus.inTransit)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'In Transit',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...activeParcels
                  .where((p) => p.status == ParcelStatus.inTransit)
                  .map(
                    (parcel) => ParcelCard(
                      parcel: parcel,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ParcelDetailsScreen(parcel: parcel),
                          ),
                        );
                      },
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDriverHome() {
    final activeRoute = MockData.mockRoutes.firstWhere(
      (r) => r.status == RouteStatus.active,
      orElse: () => MockData.mockRoutes.first,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route Overview Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Current Route',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Active',
                          style: TextStyle(
                            color: AppTheme.primaryGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildRouteStat(
                          Icons.local_shipping,
                          '${activeRoute.totalParcels} Parcels',
                          AppTheme.primaryBlue,
                        ),
                      ),
                      Expanded(
                        child: _buildRouteStat(
                          Icons.route,
                          '${activeRoute.totalDistance.toStringAsFixed(1)} km',
                          AppTheme.primaryGreen,
                        ),
                      ),
                      Expanded(
                        child: _buildRouteStat(
                          Icons.access_time,
                          '${activeRoute.stops.length} Stops',
                          AppTheme.statusPending,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    RoutePreviewScreen(route: activeRoute),
                              ),
                            );
                          },
                          child: const Text('View Route'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DriverLiveMapScreen(route: activeRoute),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGreen,
                          ),
                          child: const Text('Live Map'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Route Stops
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Route Stops',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          ...activeRoute.stops.map((stop) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                    child: Text(
                      '${stop.stopNumber}',
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(stop.address),
                  subtitle: Text('${stop.parcels.length} parcel(s)'),
                  trailing: stop.estimatedArrival != null
                      ? Text(
                          'ETA: ${_formatTime(stop.estimatedArrival!)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RoutePreviewScreen(route: activeRoute),
                      ),
                    );
                  },
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStat(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildHistoryContent(bool isCustomer, bool isDriver) {
    if (isCustomer) {
      return const HistoryScreen();
    } else {
      // Driver: Show pickup timeline
      final activeRoute = MockData.mockRoutes.firstWhere(
        (r) => r.status == RouteStatus.active,
        orElse: () => MockData.mockRoutes.first,
      );
      final parcels = activeRoute.stops
          .expand((stop) => stop.parcels)
          .toList();

      return PickupTimelineScreen(
        parcels: parcels,
        batch: MockData.mockBatches.isNotEmpty
            ? MockData.mockBatches.first
            : null,
      );
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

