import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';

class CreativeActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isExtended;

  const CreativeActionButton({
    super.key,
    this.onPressed,
    this.isExtended = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: isExtended ? 200 : 60,
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(30),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.symmetric(
              horizontal: isExtended ? 24 : 0,
              vertical: 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.add,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                if (isExtended) ...[
                  const SizedBox(width: 12),
                  const Text(
                    'New Delivery',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

