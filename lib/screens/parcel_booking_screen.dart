import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import '../widgets/modern_button.dart';
import '../widgets/app_text_field.dart';
import '../theme/icons.dart';
import '../models/address.dart';
import 'address_selection_screen.dart';
import 'payment_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class ParcelBookingScreen extends StatefulWidget {
  const ParcelBookingScreen({super.key});

  @override
  State<ParcelBookingScreen> createState() => _ParcelBookingScreenState();
}

class _ParcelBookingScreenState extends State<ParcelBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderNameController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientAddressController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _commentsController = TextEditingController();
  ParcelSize _selectedSize = ParcelSize.medium;
  DeliveryType _deliveryType = DeliveryType.standard;
  bool _isUrgent = false;
  bool _showBatchingSuggestion = true;
  bool _useMyDetails = true;
  Map<String, dynamic>? _pickupLocation;
  Map<String, dynamic>? _dropoffLocation;
  double _estimatedCost = 15.00;
  double _batchSavings = 0.0;
  User? _currentUser;

  @override
  void dispose() {
    _senderNameController.dispose();
    _recipientNameController.dispose();
    _recipientAddressController.dispose();
    _recipientPhoneController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  void _calculateCost() {
    double baseCost = 10.00;

    // Size-based pricing
    switch (_selectedSize) {
      case ParcelSize.small:
        baseCost = 10.00;
        break;
      case ParcelSize.medium:
        baseCost = 15.00;
        break;
      case ParcelSize.large:
        baseCost = 25.00;
        break;
      case ParcelSize.xlarge:
        baseCost = 40.00;
        break;
    }

    // Delivery type multiplier
    switch (_deliveryType) {
      case DeliveryType.standard:
        baseCost *= 1.0;
        break;
      case DeliveryType.express:
        baseCost *= 1.5;
        break;
      case DeliveryType.priority:
        baseCost *= 2.0;
        break;
    }

    // Urgent fee
    if (_isUrgent) {
      baseCost += 10.00;
    }

    setState(() {
      _estimatedCost = baseCost;
      _batchSavings = _showBatchingSuggestion ? 5.00 : 0.0;
    });
  }

  String _generateTrackingId() {
    // Generate a unique tracking ID: CP + timestamp + random
    final timestamp =
        DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final random =
        (DateTime.now().microsecond % 1000).toString().padLeft(3, '0');
    return 'CP$timestamp$random';
  }

  Future<void> _proceedToPayment() async {
    if (_formKey.currentState!.validate()) {
      if (_dropoffLocation == null || _pickupLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select both pickup and dropoff locations')),
        );
        return;
      }

      // Generate tracking ID
      final trackingId = _generateTrackingId();

      // Create mock parcel for payment
      final mockParcel = Parcel(
        id: 'P${DateTime.now().millisecondsSinceEpoch}',
        trackingId: trackingId,
        senderName: _senderNameController.text,
        recipientName: _recipientNameController.text,
        recipientAddress: _dropoffLocation!['address'] ?? '',
        recipientPhone: _recipientPhoneController.text,
        size: _selectedSize,
        status: ParcelStatus.pending,
        isUrgent: _isUrgent,
        deliveryType: _deliveryType,
        latitude: _dropoffLocation!['lat'],
        longitude: _dropoffLocation!['lng'],
        createdAt: DateTime.now(),
        cost: _estimatedCost,
        batchSavings: _batchSavings > 0 ? _batchSavings : null,
      );

      // Check if user is logged in
      final isLoggedIn = await AuthService.isLoggedIn();

      if (isLoggedIn) {
        // Logged-in user: go directly to payment
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              parcels: [mockParcel],
              totalAmount: _estimatedCost - _batchSavings,
              batchSavings: _batchSavings,
              requiresLogin: false,
            ),
          ),
        );
      } else {
        // Guest user: go to login first, then payment
        final loginResult = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );

        if (loginResult == true) {
          // User successfully logged in, now proceed to payment
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentScreen(
                parcels: [mockParcel],
                totalAmount: _estimatedCost - _batchSavings,
                batchSavings: _batchSavings,
                requiresLogin: false,
              ),
            ),
          );
        }
        // If login was cancelled, stay on the booking screen
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _calculateCost();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    final user = await AuthService.getCurrentUser();
    setState(() {
      _currentUser = user;
      if (isLoggedIn && user != null && _useMyDetails) {
        _senderNameController.text = user.name;
      }
    });

    // Load default address if user is logged in and no pickup location is set
    if (isLoggedIn && user != null && _pickupLocation == null) {
      await _loadDefaultAddress();
    }
  }

  Future<void> _loadDefaultAddress() async {
    try {
      // In a real app, this would load from backend API
      // For now, we'll create a mock default address
      await Future.delayed(const Duration(milliseconds: 300));

      // Mock default address (in real app, this would come from user's saved addresses)
      final defaultAddress = Address(
        id: 'default',
        label: 'Home',
        fullAddress: '123 Main St, San Francisco, CA 94102, USA',
        street: '123 Main St',
        city: 'San Francisco',
        state: 'CA',
        zipCode: '94102',
        country: 'USA',
        latitude: 37.7749,
        longitude: -122.4194,
        isDefault: true,
        createdAt: DateTime.now(),
      );

      setState(() {
        _pickupLocation = {
          'address': defaultAddress.fullAddress,
          'lat': defaultAddress.latitude,
          'lng': defaultAddress.longitude,
        };
        _recipientAddressController.text = defaultAddress.fullAddress;
      });
    } catch (e) {
      // Silently fail - user can still manually select address
      debugPrint('Failed to load default address: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Parcel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            // For guest users, going back should take them to login
            final isLoggedIn = await AuthService.isLoggedIn();
            if (!isLoggedIn) {
              Navigator.pushReplacementNamed(context, '/login');
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Batching Suggestion Banner
              if (_showBatchingSuggestion)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryBlue.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.inventory_2,
                        color: AppTheme.primaryBlue,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Batch Delivery Available!',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Save \$${_batchSavings.toStringAsFixed(2)} by batching with nearby parcels',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              // Use My Details Switch
              Card(
                child: SwitchListTile(
                  title: const Text('Use My Details for Sender'),
                  subtitle: _currentUser != null
                      ? Text('Auto-fill with ${_currentUser!.name}')
                      : const Text('Auto-fill sender information from profile'),
                  value: _useMyDetails,
                  onChanged: (value) {
                    setState(() {
                      _useMyDetails = value;
                      if (value && _currentUser != null) {
                        _senderNameController.text = _currentUser!.name;
                      } else {
                        _senderNameController.clear();
                      }
                    });
                  },
                  activeColor: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              // Sender Info
              AppTextField(
                controller: _senderNameController,
                label: 'Your Name',
                hint: 'Enter your full name',
                prefixIcon: AppIcons.profile,
                enabled: !_useMyDetails,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter sender name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Recipient Info
              AppTextField(
                controller: _recipientNameController,
                label: 'Recipient Name',
                hint: 'Enter recipient full name',
                prefixIcon: AppIcons.profile,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter recipient name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Address Selection Button
              ModernButton(
                label: 'Select Pickup & Dropoff Addresses',
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddressSelectionScreen(
                        pickupAddress: _pickupLocation?['address'],
                        pickupLat: _pickupLocation?['lat'],
                        pickupLng: _pickupLocation?['lng'],
                        dropoffAddress: _dropoffLocation?['address'],
                        dropoffLat: _dropoffLocation?['lat'],
                        dropoffLng: _dropoffLocation?['lng'],
                      ),
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      _pickupLocation = result['pickup'];
                      _dropoffLocation = result['dropoff'];
                      _recipientAddressController.text =
                          result['dropoff']['address'];
                    });
                  }
                },
                icon: Icons.map,
                type: ButtonType.outline,
                width: double.infinity,
              ),
              const SizedBox(height: 16),
              // Display selected addresses
              if (_pickupLocation != null || _dropoffLocation != null) ...[
                if (_pickupLocation != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.location_on,
                          color: AppTheme.primary),
                      title: const Text('Pickup Address'),
                      subtitle: Text(_pickupLocation!['address'] ?? ''),
                    ),
                  ),
                if (_dropoffLocation != null)
                  Card(
                    child: ListTile(
                      leading:
                          const Icon(Icons.location_on, color: AppTheme.error),
                      title: const Text('Dropoff Address'),
                      subtitle: Text(_dropoffLocation!['address'] ?? ''),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 16),
              AppTextField(
                controller: _recipientPhoneController,
                label: 'Recipient Phone',
                hint: 'Enter phone number',
                prefixIcon: AppIcons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter recipient phone';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Parcel Size
              Text(
                'Parcel Size',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSizeOption(ParcelSize.small, 'Small'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSizeOption(ParcelSize.medium, 'Medium'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSizeOption(ParcelSize.large, 'Large'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSizeOption(ParcelSize.xlarge, 'XL'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Delivery Type
              Text(
                'Delivery Type',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDeliveryTypeOption(
                      DeliveryType.standard,
                      'Standard',
                      Icons.local_shipping,
                      'Regular delivery',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildDeliveryTypeOption(
                      DeliveryType.express,
                      'Express',
                      Icons.flash_on,
                      'Faster delivery',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildDeliveryTypeOption(
                      DeliveryType.priority,
                      'Priority',
                      Icons.priority_high,
                      'Urgent delivery',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Urgent Toggle
              Card(
                child: SwitchListTile(
                  title: const Text('Mark as Urgent'),
                  subtitle: const Text('Additional priority handling (+ \$10)'),
                  value: _isUrgent,
                  onChanged: (value) {
                    setState(() {
                      _isUrgent = value;
                      if (value) {
                        _deliveryType = DeliveryType.priority;
                      }
                    });
                    _calculateCost();
                  },
                  activeColor: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              // Comments/Instructions
              Text(
                'Delivery Instructions (Optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _commentsController,
                label: 'Delivery Instructions',
                hint: 'Any special delivery instructions...',
                prefixIcon: AppIcons.edit,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 24),
              // Cost Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cost Summary',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Estimated Cost'),
                          Text(
                            '\$${_estimatedCost.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (_batchSavings > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Batch Savings',
                              style: TextStyle(color: AppTheme.primary),
                            ),
                            Text(
                              '-\$${_batchSavings.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '\$${(_estimatedCost - _batchSavings).toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Payment Button
              ModernButton(
                label: 'Proceed to Payment',
                onPressed: _proceedToPayment,
                icon: Icons.payment,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSizeOption(ParcelSize size, String label) {
    final isSelected = _selectedSize == size;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedSize = size);
        _calculateCost();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withOpacity(0.1)
              : AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryTypeOption(
    DeliveryType type,
    String label,
    IconData icon,
    String subtitle,
  ) {
    final isSelected = _deliveryType == type;
    return GestureDetector(
      onTap: () {
        setState(() => _deliveryType = type);
        _calculateCost();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withOpacity(0.1)
              : AppTheme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
