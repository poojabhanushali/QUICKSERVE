import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ServiceIllustration extends StatelessWidget {
  final String imageAsset;
  final String category;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const ServiceIllustration({
    super.key,
    required this.imageAsset,
    required this.category,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurfaceVariant : AppColors.skyTint;
    final iconColor = isDark ? const Color(0xFF60A5FA) : AppColors.deepNavy;

    if (imageAsset == 'custom:bathroom' || !imageAsset.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: borderRadius,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                right: -14,
                bottom: -14,
                child: Icon(
                  _iconForCategory(category),
                  size: 72,
                  color: iconColor.withValues(alpha: 0.08),
                ),
              ),
              Icon(
                _iconForCategory(category),
                size: 36,
                color: iconColor,
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Container(
              color: bgColor,
              alignment: Alignment.center,
              child: Icon(
                _iconForCategory(category),
                size: 32,
                color: iconColor,
              ),
            );
          },
        ),
      ),
    );
  }

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'Cleaning':
        return Icons.cleaning_services_outlined;
      case 'Appliances & HVAC':
        return Icons.ac_unit_outlined;
      case 'Plumbing':
        return Icons.plumbing_outlined;
      case 'Electrical':
        return Icons.electrical_services_outlined;
      case 'Painting':
        return Icons.format_paint_outlined;
      default:
        return Icons.home_repair_service_outlined;
    }
  }
}
