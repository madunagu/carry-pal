import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_image.dart';
import '../widgets/modern_button.dart';
import '../models/user.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final User? user;
  final double balance;

  const ProfileScreen({
    super.key,
    this.user,
    this.balance = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = user != null;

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
                    ProfileImage(
                      imageUrl: user?.avatarUrl,
                      initials: user?.name.substring(0, 2).toUpperCase(),
                      size: 100,
                    ),
                    const SizedBox(height: 16),
                    if (isLoggedIn) ...[
                      Text(
                        user!.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user!.email,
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
                          color: AppTheme.primaryGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '\$${balance.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppTheme.primaryGreen,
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
            // Menu Items
            _buildMenuSection(
              context,
              'Account',
              [
                _MenuItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: () {},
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
                onPressed: () {
                  // Handle logout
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

