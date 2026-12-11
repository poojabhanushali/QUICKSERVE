import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/time_slot_model.dart';
import '../../providers/booking_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../routes/app_routes.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/time_slot_card.dart';

class TimeSlotSelectionScreen extends StatefulWidget {
  const TimeSlotSelectionScreen({super.key});

  @override
  State<TimeSlotSelectionScreen> createState() =>
      _TimeSlotSelectionScreenState();
}

class _TimeSlotSelectionScreenState extends State<TimeSlotSelectionScreen> {
  String? _validationError;

  void _handleSlotTap(TimeSlotModel slot) {
    if (!slot.isAvailable) {
      setState(() {
        _validationError =
            'The ${slot.displayLabel} slot is already booked on this date. Please select an open window.';
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${slot.displayLabel} is unavailable.'),
          ),
        );
      return;
    }

    try {
      setState(() => _validationError = null);
      context.read<BookingProvider>().selectTimeSlot(slot);
    } on BookingValidationException catch (e) {
      setState(() => _validationError = e.message);
    }
  }

  void _continueToReview() {
    final provider = context.read<BookingProvider>();
    final err = provider.validateStepBeforeReview();
    if (err.isNotEmpty) {
      setState(() => _validationError = err);
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.bookingReview);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = context.watch<BookingProvider>();
    final service = provider.selectedService;
    final date = provider.selectedDate;

    if (service == null || date == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Select Time Slot')),
        body: EmptyStateWidget(
          icon: Icons.event_busy_outlined,
          title: 'Missing booking details',
          message: 'Select a service and date before picking a time slot.',
          actionLabel: 'Go Back',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final slots = provider.slotsForSelectedDate;
    final availableCount = slots.where((s) => s.isAvailable).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Time Slot'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${BookingDateUtils.formatLongReadable(date)} · $availableCount of ${slots.length} slots open',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_validationError != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.danger,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _validationError!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (provider.isLoadingSlots && slots.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (slots.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.access_time_rounded,
                    title: 'No time slots configured',
                    message: 'Please retry loading time slots.',
                    actionLabel: 'Reload',
                    onAction: () => provider.loadSlotsForDate(date),
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < slots.length; i++) ...[
                        TimeSlotCard(
                          slot: slots[i],
                          isSelected: provider.selectedSlot?.id == slots[i].id,
                          onTap: () => _handleSlotTap(slots[i]),
                        ),
                        if (i < slots.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: Border(
                  top: BorderSide(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _continueToReview,
                  child: const Text('Review Booking'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
