import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_button.dart';
import 'home_screen.dart';
import '../models/user.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setBool('onboarding_completed', true);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(userType: UserType.customer),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Page View
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            children: [
              _buildOnboardingPage(
                title: 'Easy Shipping, Faster Business',
                description:
                    'Streamline your logistics with our efficient delivery network and smart routing technology',
                backgroundImage: 'images/onboarding/onboard-2.png',
              ),
              _buildOnboardingPage(
                title: 'Real-Time Tracking',
                description:
                    'Monitor your shipments with live GPS tracking and instant delivery updates',
                backgroundColor: Colors.white,
                backgroundImage: 'images/onboarding/onboard-3.png',
              ),
              _buildOnboardingPage(
                title: 'Cost-Effective Solutions',
                description:
                    'Reduce shipping costs with dynamic batching and optimized route planning',
                backgroundColor: AppTheme.lightBlue,
                backgroundImage: 'images/onboarding/onboard-4.png',
              ),
              _buildOnboardingPage(
                title: 'Reliable & Secure',
                description:
                    'Your packages are handled with care and delivered safely to their destination',
                backgroundColor: AppTheme.lightGray,
                backgroundImage: 'images/onboarding/onboard-1.png',
              ),
            ],
          ),
          // Action buttons at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: _currentPage == _totalPages - 1
                  ? ModernButton(
                      label: 'Get Started',
                      onPressed: _completeOnboarding,
                      width: double.infinity,
                      backgroundColor: AppTheme.primaryBlue,
                      icon: Icons.arrow_forward,
                    )
                  : SlideToContinueButton(
                      onPressed: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardingPage({
    required String title,
    required String description,
    String? backgroundImage,
    Color? backgroundColor,
  }) {
    return Container(
      decoration: backgroundColor != null
          ? BoxDecoration(color: backgroundColor)
          : const BoxDecoration(color: Colors.white),
      child: Stack(
        children: [
          if (backgroundImage != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom:
                  300, // Stop 200pt from bottom (accounting for text area + 20pt buffer)
              child: Image.asset(
                backgroundImage,
                fit: BoxFit.cover,
              ),
            ),
          // White fade overlay - starts where background image ends
          Positioned(
            bottom: 262, // Start 20pt above text area
            left: 28,
            right: 0,
            height: 20, // Cover the text area with white background
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(
                _totalPages,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        _currentPage == index ? Colors.black : AppTheme.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Slide indicators (moved above text
                const SizedBox(height: 32),
                Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: const Color(0xFF2C2C2C),
                        fontWeight: FontWeight.w800,
                        height: 38 / 32,
                        fontSize: 32,
                      ),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFA6A6A6),
                        fontSize: 14,
                        height: 18 / 14,
                      ),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 100), // Space for buttons
              ],
            ),
          ),
        ],
      ),
    );
  }
}
