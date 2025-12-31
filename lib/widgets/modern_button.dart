import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';

class SlideToContinueButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const SlideToContinueButton({
    super.key,
    required this.onPressed,
    this.label = 'Slide to continue',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFB6ABE7),
        borderRadius: BorderRadius.circular(70),
        // boxShadow: [
        //   BoxShadow(
        //     color: AppTheme.primaryBlue.withOpacity(0.3),
        //     blurRadius: 12,
        //     offset: const Offset(0, 4),
        //   ),
        // ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.package,
                    color: Colors.black,
                    size: 18,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0XFF4D486D),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons
                      .keyboard_double_arrow_right_rounded, // parcel/package icon
                  color: Color(0XFF5A5486),
                  size: 18,
                ),
                const SizedBox(width: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum ButtonType { primary, secondary, outline, text }

class ModernButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final Color? backgroundColor;
  final Color? textColor;

  const ModernButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _getButtonStyle();
    final textStyle = _getTextStyle();

    Widget buttonContent;

    // Use SlideToContinueButton style for primary buttons with icons
    if (type == ButtonType.primary && icon != null && !isLoading) {
      buttonContent = Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.black,
              size: 18,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF4D486D),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            AppIcons.forward,
            color: AppTheme.primaryDark,
            size: 18,
          ),
          const SizedBox(width: 18),
        ],
      );
    } else {
      // Default layout for other button types
      buttonContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          else ...[
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label, style: textStyle),
          ],
        ],
      );
    }

    if (width != null) {
      buttonContent = SizedBox(width: width, child: buttonContent);
    }

    Widget buttonWidget = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: buttonContent,
    );

    // Add gradient background for primary and secondary buttons
    if (type == ButtonType.primary || type == ButtonType.secondary) {
      final gradient = type == ButtonType.primary
          ? AppTheme.primaryGradient
          : AppTheme.secondaryGradient;

      buttonWidget = Container(
        decoration: BoxDecoration(
          gradient: onPressed != null ? gradient : null,
          borderRadius: type == ButtonType.primary
              ? BorderRadius.circular(70)
              : BorderRadius.circular(16),
          color: onPressed == null
              ? AppTheme.textSecondary.withOpacity(0.1)
              : null,
        ),
        child: buttonWidget,
      );
    }

    return buttonWidget;
  }

  ButtonStyle _getButtonStyle() {
    switch (type) {
      case ButtonType.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? Colors.white,
          padding: const EdgeInsets.all(4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(70),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        ).copyWith(
          backgroundColor: MaterialStateProperty.all(Colors.transparent),
        );
      case ButtonType.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        );
      case ButtonType.outline:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? AppTheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: backgroundColor ?? AppTheme.primary,
              width: 2,
            ),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        );
      case ButtonType.text:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? AppTheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        );
    }
  }

  TextStyle _getTextStyle() {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: textColor ??
          (type == ButtonType.outline || type == ButtonType.text
              ? AppTheme.primary
              : Colors.white),
    );
  }
}
