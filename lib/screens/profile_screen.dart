import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_image.dart';
import '../widgets/modern_button.dart';
import '../widgets/app_text_field.dart';
import '../models/user.dart';
import '../models/address.dart';
import '../services/auth_service.dart';
import '../services/places_service.dart';
import '../theme/icons.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User? user;
  final double balance;

  const ProfileScreen({
    super.key,
    this.user,
    this.balance = 0.0,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _currentUser;
  String? _profileImagePath;
  bool _isLoading = false;

  // Address management
  List<Address> _addresses = [];
  bool _isLoadingAddresses = false;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _currentUser = user ?? widget.user;
    });
    await _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    if (_currentUser == null) return;

    setState(() => _isLoadingAddresses = true);
    try {
      // In a real app, this would load from a backend API
      // For now, we'll load mock addresses
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _addresses = [
          Address(
            id: '1',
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
            createdAt: DateTime.now().subtract(const Duration(days: 30)),
          ),
          Address(
            id: '2',
            label: 'Work',
            fullAddress: '456 Market St, San Francisco, CA 94105, USA',
            street: '456 Market St',
            city: 'San Francisco',
            state: 'CA',
            zipCode: '94105',
            country: 'USA',
            latitude: 37.7849,
            longitude: -122.4094,
            isDefault: false,
            createdAt: DateTime.now().subtract(const Duration(days: 15)),
          ),
        ];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load addresses: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingAddresses = false);
      }
    }
  }

  Future<void> _setDefaultAddress(String addressId) async {
    setState(() {
      _addresses = _addresses.map((address) {
        return address.copyWith(isDefault: address.id == addressId);
      }).toList();
    });

    // In a real app, save to backend
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Default address updated')),
    );
  }

  Future<void> _deleteAddress(String addressId) async {
    final addressToDelete = _addresses.firstWhere((addr) => addr.id == addressId);
    if (addressToDelete.isDefault && _addresses.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete default address. Set another address as default first.'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    setState(() {
      _addresses.removeWhere((address) => address.id == addressId);
    });

    // In a real app, delete from backend
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address deleted')),
    );
  }

  void _showAddAddressDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddressFormDialog(
        onSave: (address) {
          setState(() {
            _addresses.add(address);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address added successfully')),
          );
        },
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() => _isLoading = true);

      // Request permissions
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        if (!cameraStatus.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Camera permission is required to take photos'),
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      } else {
        final photosStatus = await Permission.photos.request();
        if (!photosStatus.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Photo library permission is required to select images'),
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      }

      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        setState(() {
          _profileImagePath = pickedFile.path;
        });

        // Update user profile with new image
        // In a real app, you would upload this to a server
        // For now, we'll just save the local path
        if (_currentUser != null) {
          await AuthService.updateProfile(
            avatarUrl: _profileImagePath,
          );
          
          // Reload user to get updated profile
          await _loadUserProfile();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile image updated successfully'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_profileImagePath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.error),
                title: const Text('Remove Photo', style: TextStyle(color: AppTheme.error)),
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    _profileImagePath = null;
                  });
                  if (_currentUser != null) {
                    await AuthService.updateProfile(avatarUrl: '');
                    await _loadUserProfile();
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = _currentUser != null;
    final displayImageUrl = _profileImagePath != null
        ? _profileImagePath
        : _currentUser?.avatarUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        ProfileImage(
                          imageUrl: displayImageUrl,
                          name: _currentUser?.name,
                          size: 100,
                        ),
                        if (isLoggedIn)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: IconButton(
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                                onPressed: _isLoading ? null : _showImagePickerOptions,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (isLoggedIn) ...[
                      Text(
                        _currentUser!.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentUser!.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ] else ...[
                      Text(
                        'Guest User',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      ModernButton(
                        label: 'Login / Sign Up',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        type: ButtonType.outline,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Balance Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Account Balance',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Icon(
                          Icons.account_balance_wallet,
                          color: AppTheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '\$${widget.balance.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ModernButton(
                            label: 'Add Funds',
                            onPressed: () {
                              // Handle add funds
                            },
                            type: ButtonType.outline,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ModernButton(
                            label: 'Withdraw',
                            onPressed: () {
                              // Handle withdraw
                            },
                            type: ButtonType.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Address Management
            if (isLoggedIn) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'My Addresses',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          IconButton(
                            icon: Icon(AppIcons.add, color: AppTheme.primary),
                            onPressed: _showAddAddressDialog,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_isLoadingAddresses)
                        const Center(child: CircularProgressIndicator())
                      else if (_addresses.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                AppIcons.location,
                                size: 48,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No addresses saved',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _showAddAddressDialog,
                                child: Text(
                                  'Add your first address',
                                  style: TextStyle(color: AppTheme.primary),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _addresses.length,
                          itemBuilder: (context, index) {
                            final address = _addresses[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: address.isDefault
                                        ? AppTheme.primary.withOpacity(0.1)
                                        : AppTheme.surfaceVariant,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    AppIcons.location,
                                    color: address.isDefault
                                        ? AppTheme.primary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(address.label),
                                    if (address.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          'Default',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                subtitle: Text(
                                  address.fullAddress,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    switch (value) {
                                      case 'set_default':
                                        _setDefaultAddress(address.id);
                                        break;
                                      case 'edit':
                                        // Edit address
                                        break;
                                      case 'delete':
                                        _deleteAddress(address.id);
                                        break;
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    if (!address.isDefault)
                                      const PopupMenuItem(
                                        value: 'set_default',
                                        child: Text('Set as Default'),
                                      ),
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    if (_addresses.length > 1)
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Menu Items
            _buildMenuSection(
              context,
              'Account',
              [
                _MenuItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: () {
                    if (isLoggedIn) {
                      _showImagePickerOptions();
                    }
                  },
                ),
                _MenuItem(
                  icon: Icons.payment,
                  title: 'Payment Methods',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.history,
                  title: 'Transaction History',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMenuSection(
              context,
              'Settings',
              [
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.location_on_outlined,
                  title: 'Location Settings',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () {},
                ),
              ],
            ),
            if (isLoggedIn) ...[
              const SizedBox(height: 16),
              ModernButton(
                label: 'Logout',
                onPressed: () async {
                  await AuthService.logout();
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  }
                },
                type: ButtonType.outline,
                textColor: AppTheme.error,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    String title,
    List<_MenuItem> items,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          const Divider(height: 1),
          ...items.map((item) => ListTile(
                leading: Icon(item.icon, color: AppTheme.textSecondary),
                title: Text(item.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: item.onTap,
              )),
        ],
      ),
    );
  }
}

class AddressFormDialog extends StatefulWidget {
  final Function(Address) onSave;
  final Address? addressToEdit;

  const AddressFormDialog({
    super.key,
    required this.onSave,
    this.addressToEdit,
  });

  @override
  State<AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<AddressFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _addressController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  bool _isLoading = false;
  List<PlacePrediction> _predictions = [];

  @override
  void initState() {
    super.initState();
    if (widget.addressToEdit != null) {
      final address = widget.addressToEdit!;
      _labelController.text = address.label;
      _addressController.text = address.fullAddress;
      _streetController.text = address.street;
      _cityController.text = address.city;
      _stateController.text = address.state;
      _zipController.text = address.zipCode;
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _addressController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() => _predictions = []);
      return;
    }

    try {
      final predictions = await PlacesService.searchPlaces(query);
      setState(() => _predictions = predictions);
    } catch (e) {
      // Handle error silently
      setState(() => _predictions = []);
    }
  }

  Future<void> _selectPlace(PlacePrediction prediction) async {
    try {
      setState(() => _isLoading = true);
      final placeDetails = await PlacesService.getPlaceDetails(prediction.placeId);

      setState(() {
        _addressController.text = placeDetails.formattedAddress;
        _predictions = [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get address details: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) return;

    final address = Address(
      id: widget.addressToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      label: _labelController.text,
      fullAddress: _addressController.text,
      street: _streetController.text,
      city: _cityController.text,
      state: _stateController.text,
      zipCode: _zipController.text,
      country: 'USA',
      latitude: widget.addressToEdit?.latitude ?? 37.7749,
      longitude: widget.addressToEdit?.longitude ?? -122.4194,
      createdAt: widget.addressToEdit?.createdAt ?? DateTime.now(),
    );

    widget.onSave(address);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            widget.addressToEdit != null ? 'Edit Address' : 'Add New Address',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _labelController,
                  label: 'Address Label',
                  hint: 'e.g., Home, Work, Other',
                  prefixIcon: AppIcons.edit,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Please enter a label';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    AppTextField(
                      controller: _addressController,
                      label: 'Full Address',
                      hint: 'Search for address',
                      prefixIcon: AppIcons.location,
                      onChanged: _searchPlaces,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Please enter an address';
                        return null;
                      },
                    ),
                    if (_predictions.isNotEmpty)
                      Positioned(
                        top: 80,
                        left: 0,
                        right: 0,
                        child: Container(
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _predictions.length,
                            itemBuilder: (context, index) {
                              final prediction = _predictions[index];
                              return ListTile(
                                leading: Icon(AppIcons.location, color: AppTheme.primary),
                                title: Text(prediction.mainText),
                                subtitle: Text(prediction.secondaryText),
                                onTap: () => _selectPlace(prediction),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _cityController,
                        label: 'City',
                        hint: 'City',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTextField(
                        controller: _stateController,
                        label: 'State',
                        hint: 'State',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _zipController,
                  label: 'ZIP Code',
                  hint: 'ZIP Code',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                ModernButton(
                  label: widget.addressToEdit != null ? 'Update Address' : 'Save Address',
                  onPressed: _isLoading ? null : _saveAddress,
                  icon: widget.addressToEdit != null ? Icons.save : Icons.add,
                  width: double.infinity,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}

