import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/price_formatter.dart';
import '../../providers/booking_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../routes/app_routes.dart';
import '../../widgets/empty_state.dart';

class DateSelectionScreen extends StatefulWidget {
  const DateSelectionScreen({super.key});

  @override
  State<DateSelectionScreen> createState() => _DateSelectionScreenState();
}

class _DateSelectionScreenState extends State<DateSelectionScreen> {
  String? _validationError;

  Future<void> _onSelectDate(DateTime date) async {
    try {
      setState(() => _validationError = null);
      await context.read<BookingProvider>().selectDate(date);
    } on BookingValidationException catch (e) {
      setState(() => _validationError = e.message);
    }
  }

  void _stepDay(int deltaDays) {
    final provider = context.read<BookingProvider>();
    final today = BookingDateUtils.dateOnly(DateTime.now());
    final current = provider.selectedDate ?? today;
    final candidate = current.add(Duration(days: deltaDays));

    if (!BookingDateUtils.isValidBookingDate(candidate)) {
      setState(() {
        _validationError =
            'Past dates cannot be selected. Choose today or a future date.';
      });
      return;
    }
    _onSelectDate(candidate);
  }

  void _continueToTimeSlots() {
    final provider = context.read<BookingProvider>();
    if (provider.selectedService == null) {
      setState(() => _validationError = 'Please select a service first.');
      return;
    }
    if (provider.selectedDate == null) {
      setState(() => _validationError = 'Please choose a service date.');
      return;
    }
    if (!BookingDateUtils.isValidBookingDate(provider.selectedDate!)) {
      setState(() {
        _validationError =
            'Past dates cannot be selected. Choose today or a future date.';
      });
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.timeSlotSelection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bookingProvider = context.watch<BookingProvider>();
    final service = bookingProvider.selectedService;

    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Select Date')),
        body: EmptyStateWidget(
          icon: Icons.home_repair_service_outlined,
          title: 'No service selected',
          message: 'Select a QuickServe service before picking a date.',
          actionLabel: 'Browse Services',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final today = BookingDateUtils.dateOnly(DateTime.now());
    final maxDate = today.add(const Duration(days: 90));
    final selectedDate =
        bookingProvider.selectedDate ?? today.add(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Date'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Selected service summary bar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: isDark
                              ? const Color(0xFF60A5FA)
                              : AppColors.softBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${PriceFormatter.formatInr(service.price)} · ${PriceFormatter.formatDuration(service.durationMinutes)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Quick date navigation & readable highlight
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Selected Date',
                              style: theme.textTheme.labelMedium,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Previous day',
                                  onPressed: () => _stepDay(-1),
                                  icon: const Icon(Icons.chevron_left_rounded),
                                ),
                                IconButton(
                                  tooltip: 'Next day',
                                  onPressed: () => _stepDay(1),
                                  icon: const Icon(Icons.chevron_right_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          BookingDateUtils.formatLongReadable(selectedDate),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF60A5FA)
                                : AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Today'),
                              selected: BookingDateUtils.toStorageDate(
                                    selectedDate,
                                  ) ==
                                  BookingDateUtils.toStorageDate(today),
                              onSelected: (_) => _onSelectDate(today),
                            ),
                            ChoiceChip(
                              label: const Text('Tomorrow'),
                              selected: BookingDateUtils.toStorageDate(
                                    selectedDate,
                                  ) ==
                                  BookingDateUtils.toStorageDate(
                                    today.add(const Duration(days: 1)),
                                  ),
                              onSelected: (_) => _onSelectDate(
                                today.add(const Duration(days: 1)),
                              ),
                            ),
                            ChoiceChip(
                              label: const Text('In 2 Days'),
                              selected: BookingDateUtils.toStorageDate(
                                    selectedDate,
                                  ) ==
                                  BookingDateUtils.toStorageDate(
                                    today.add(const Duration(days: 2)),
                                  ),
                              onSelected: (_) => _onSelectDate(
                                today.add(const Duration(days: 2)),
                              ),
                            ),
                          ],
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

                Card(
                  child: CalendarDatePicker(
                    initialDate:
                        selectedDate.isBefore(today) ? today : selectedDate,
                    firstDate: today,
                    lastDate: maxDate,
                    onDateChanged: _onSelectDate,
                  ),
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
                  onPressed: _continueToTimeSlots,
                  child: const Text('Select Time Slot'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
