import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProfileImage extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final String? initials;
  final double size;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const ProfileImage({
    super.key,
    this.imageUrl,
    this.name,
    this.initials,
    this.size = 48,
    this.backgroundColor,
    this.onTap,
  });

  String _getInitials() {
    if (initials != null && initials!.isNotEmpty) {
      return initials!.toUpperCase();
    }
    if (name != null && name!.isNotEmpty) {
      List<String> parts = name!.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.isNotEmpty) {
        return parts[0][0].toUpperCase();
      }
    }
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final isLocalFile = imageUrl != null && 
        (imageUrl!.startsWith('/') || imageUrl!.startsWith('file://'));
    
    Widget imageWidget;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: isLocalFile
            ? Image.file(
                File(imageUrl!.replaceFirst('file://', '')),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
              )
            : Image.network(
                imageUrl!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
              ),
      );
    } else {
      imageWidget = _buildPlaceholder();
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.primaryOrange.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.primaryOrange.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          _getInitials(),
          style: TextStyle(
            color: AppTheme.primaryOrange,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

