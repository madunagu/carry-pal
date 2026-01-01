import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Authentication service to manage user login state
class AuthService {
  static const String _userKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userTypeKey = 'user_type';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userAvatarKey = 'user_avatar';

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Get current user
  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    
    if (!isLoggedIn) return null;

    final userTypeString = prefs.getString(_userTypeKey);
    if (userTypeString == null) return null;

    UserType userType;
    switch (userTypeString) {
      case 'customer':
        userType = UserType.customer;
        break;
      case 'driver':
        userType = UserType.driver;
        break;
      case 'admin':
        userType = UserType.admin;
        break;
      default:
        return null;
    }

    return User(
      id: prefs.getString(_userKey) ?? '',
      name: prefs.getString(_userNameKey) ?? 'User',
      email: prefs.getString(_userEmailKey) ?? '',
      phone: prefs.getString('user_phone'),
      type: userType,
      avatarUrl: prefs.getString(_userAvatarKey),
    );
  }

  /// Login user
  static Future<void> login(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userKey, user.id);
    await prefs.setString(_userTypeKey, user.type.name);
    await prefs.setString(_userNameKey, user.name);
    await prefs.setString(_userEmailKey, user.email);
    if (user.phone != null) {
      await prefs.setString('user_phone', user.phone!);
    }
    if (user.avatarUrl != null) {
      await prefs.setString(_userAvatarKey, user.avatarUrl!);
    }
  }

  /// Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_userKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove('user_phone');
    await prefs.remove(_userAvatarKey);
  }

  /// Update user profile
  static Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) {
      await prefs.setString(_userNameKey, name);
    }
    if (email != null) {
      await prefs.setString(_userEmailKey, email);
    }
    if (phone != null) {
      await prefs.setString('user_phone', phone);
    }
    if (avatarUrl != null) {
      await prefs.setString(_userAvatarKey, avatarUrl);
    }
  }
}



