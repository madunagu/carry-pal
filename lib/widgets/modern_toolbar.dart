import 'package:carry_pall/screens/notifications_screen.dart';
import 'package:carry_pall/screens/messages_screen.dart';
import 'package:carry_pall/screens/profile_screen.dart';
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../screens/login_screen.dart';
import '../theme/app_theme.dart';
import 'profile_image.dart';

class ModernToolbar extends StatelessWidget implements PreferredSizeWidget {
  const ModernToolbar(
      {super.key,
      this.currentUser,
      required this.isLoggedIn,
      required this.isCustomer,
      required this.checkAuthStatus})
      : super();

  final User? currentUser;
  final bool isLoggedIn;
  final bool isCustomer;
  final Function checkAuthStatus;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(children: [
        Container(
          // padding: const EdgeInsets.only(left: 18),
          child: isLoggedIn && currentUser != null
              ? ProfileImage(
                  imageUrl: currentUser!.avatarUrl,
                  name: currentUser!.name,
                  size: 50,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                    checkAuthStatus();
                  },
                )
              : TextButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                    checkAuthStatus();
                  },
                  icon: const Icon(Icons.login, size: 18),
                  label: const Text('Login'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                  ),
                ),
        ),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hey! ${currentUser != null ? currentUser!.name.split(' ').first : 'Guest'}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    // fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
            ),
            Text(
              isCustomer ? 'Customer' : 'Driver',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: const BoxDecoration(
                color: AppTheme.lightGray,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                style: const ButtonStyle(
                  alignment: Alignment.center,
                ),
                icon: const Icon(Icons.message_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MessagesScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 50,
              width: 50,
              decoration: const BoxDecoration(
                color: AppTheme.lightGray,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                style: const ButtonStyle(
                  alignment: Alignment.center,
                ),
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
            ),
          ],
        )
      ]),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(200);
}
