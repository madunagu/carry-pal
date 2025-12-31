import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../theme/app_theme.dart';
import '../models/user.dart';
import '../config/app_config.dart';
import '../services/auth_service.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_text_field.dart';
import 'home_screen.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      // Mock login - determine user type
      final input = _emailOrPhoneController.text;
      final userType = input.contains('driver') ? UserType.driver : UserType.customer;

      // Create user and save to auth service
      final user = User(
        id: 'U${DateTime.now().millisecondsSinceEpoch}',
        name: input.contains('@') ? (input.split('@')[0].isNotEmpty ? input.split('@')[0] : 'User') : 'User',
        email: input.contains('@') ? input : 'guest@example.com', // Provide default email for phone login
        phone: input.contains('@') ? null : input,
        type: userType,
      );

      await AuthService.login(user);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userType: userType),
          ),
        );
      }
    }
  }

  void _continueAsGuest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(userType: UserType.customer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                // Welcome Back with alternating colors (black and darker blue)
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Welcome ',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: Colors.black,
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      TextSpan(
                        text: 'Back',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: AppTheme.darkBlue,
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to continue your journey',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                ModernTextField(
                  controller: _emailOrPhoneController,
                  hint: 'Phone or Email',
                  icon: Icons.person_outlined,
                  keyboardType: TextInputType.emailAddress, // Will auto-detect
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone or email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                ModernTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  icon: Icons.lock_outlined,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: AppTheme.primaryOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                ModernButton(
                  label: 'Sign In',
                  onPressed: _handleLogin,
                  icon: Icons.login,
                  width: double.infinity,
                ),

                const SizedBox(height: 16),

                // Sign up link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Sign Up',
                        style: TextStyle(
                          color: AppTheme.primaryOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: AppTheme.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                    Expanded(child: Divider(color: AppTheme.border)),
                  ],
                ),

                const SizedBox(height: 24),

                // Google Sign In Button
                ModernButton(
                  label: 'Continue with Google',
                  onPressed: _handleGoogleSignIn,
                  icon: Icons.g_mobiledata,
                  type: ButtonType.outline,
                  width: double.infinity,
                  backgroundColor: Colors.white,
                  textColor: AppTheme.textPrimary,
                ),

                const SizedBox(height: 24),

                // Continue as guest - tiny 'x' at corner
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: _continueAsGuest,
                    icon: const Icon(Icons.close, size: 20),
                    color: AppTheme.textSecondary.withOpacity(0.6),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final googleClientId = AppConfig.googleClientId;
      
      if (googleClientId == null || googleClientId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Sign In not configured. Please add GOOGLE_CLIENT_ID to .env file'),
          ),
        );
        return;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: googleClientId,
      );

      final GoogleSignInAccount? account = await googleSignIn.signIn();
      
      if (account != null) {
        // Successfully signed in - create user and save
        final user = User(
          id: account.id,
          name: account.displayName ?? 'User',
          email: account.email,
          avatarUrl: account.photoUrl,
          type: UserType.customer,
        );

        await AuthService.login(user);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomeScreen(userType: UserType.customer),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Sign In failed: $e')),
      );
    }
  }
}

