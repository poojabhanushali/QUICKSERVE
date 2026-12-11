import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/time_slot_model.dart';

class TimeSlotCard extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final VoidCallback onTap;

  const TimeSlotCard({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final available = slot.isAvailable;

    final Color bgColor;
    final Color borderColor;
    final Color textColor;
    final Color subColor;

    if (!available) {
      bgColor = isDark
          ? AppColors.darkSurfaceVariant.withValues(alpha: 0.45)
          : AppColors.lightSurfaceVariant;
      borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
      textColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
      subColor = AppColors.danger;
    } else if (isSelected) {
      bgColor = isDark ? AppColors.navyMid : AppColors.deepNavy;
      borderColor = isDark ? const Color(0xFF60A5FA) : AppColors.deepNavy;
      textColor = Colors.white;
      subColor = const Color(0xFFBFDBFE);
    } else {
      bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
      borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
      textColor =
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
      subColor = isDark ? const Color(0xFF86EFAC) : AppColors.success;
    }

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: isSelected ? 1.8 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                !available
                    ? Icons.block_rounded
                    : isSelected
                        ? Icons.check_circle_rounded
                        : Icons.access_time_rounded,
                size: 20,
                color: !available
                    ? AppColors.danger
                    : isSelected
                        ? Colors.white
                        : (isDark
                            ? const Color(0xFF60A5FA)
                            : AppColors.softBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.displayLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        decoration:
                            available ? null : TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      !available
                          ? 'Unavailable · Already Booked'
                          : isSelected
                              ? 'Selected Time Window'
                              : 'Available',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: subColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (available && !isSelected)
                Icon(
                  Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
