import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum GradientButtonType { primary, secondary }

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final GradientButtonType type;
  final IconData? icon;
  final bool isLoading;
  final double? width;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = GradientButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = type == GradientButtonType.primary
        ? LinearGradient(
            colors: [AppTheme.secondaryDark, AppTheme.secondaryLight],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          )
        : LinearGradient(
            colors: [AppTheme.primaryBlue, AppTheme.secondaryLight],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          );

    Widget buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, size: 22, color: Colors.white),
            const SizedBox(width: 10),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 18, // Larger font
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ],
    );

    if (width != null) {
      buttonContent = SizedBox(width: width, child: buttonContent);
    }

    return Container(
      decoration: BoxDecoration(
        gradient: onPressed != null ? gradient : null,
        borderRadius: BorderRadius.circular(50), // Fully rounded
        color: onPressed == null ? AppTheme.textSecondary.withOpacity(0.3) : null,
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20), // Increased padding
            child: buttonContent,
          ),
        ),
      ),
    );
  }
}