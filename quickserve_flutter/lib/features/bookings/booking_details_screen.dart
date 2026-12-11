import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/price_formatter.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../widgets/booking_card.dart';

class BookingDetailsScreen extends StatefulWidget {
  final BookingModel initialBooking;

  const BookingDetailsScreen({super.key, required this.initialBooking});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  Future<void> _confirmAndCancel(BookingModel booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: Text(
          'Are you sure you want to cancel ${booking.serviceNameSnapshot} (${booking.bookingReference})? The reserved time slot will become available again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Cancellation'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || booking.id == null) return;

    try {
      await context.read<BookingProvider>().cancelBooking(booking.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Booking cancelled. Time slot availability has been restored.',
          ),
        ),
      );
    } on BookingValidationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel booking: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = context.watch<BookingProvider>();

    // Always resolve latest state from BookingProvider so status updates reflect immediately
    final booking = provider.bookings.firstWhere(
      (b) => b.id == widget.initialBooking.id,
      orElse: () => widget.initialBooking,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Booking Reference',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    booking.bookingReference,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? const Color(0xFF60A5FA)
                                          : AppColors.deepNavy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            BookingStatusBadge(status: booking.status),
                          ],
                        ),
                        const Divider(height: 24),
                        _DetailRowItem(
                          label: 'Service',
                          value: booking.serviceNameSnapshot,
                        ),
                        const SizedBox(height: 12),
                        _DetailRowItem(
                          label: 'Scheduled Date',
                          value: BookingDateUtils.formatReadable(
                            booking.bookingDate,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DetailRowItem(
                          label: 'Time Slot',
                          value: booking.timeSlotLabel,
                        ),
                        const SizedBox(height: 12),
                        _DetailRowItem(
                          label: 'Estimated Duration',
                          value: PriceFormatter.formatDuration(
                            booking.durationSnapshot,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DetailRowItem(
                          label: 'Price',
                          value:
                              PriceFormatter.formatInr(booking.priceSnapshot),
                        ),
                        if (booking.notes != null &&
                            booking.notes!.isNotEmpty) ...[
                          const Divider(height: 24),
                          Text(
                            'Customer Notes',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.notes!,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Record Audit',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DetailRowItem(
                          label: 'Record Type',
                          value: booking.isDemo
                              ? 'Seeded Demo Record'
                              : 'Customer Booking',
                        ),
                        if (booking.cancelledAt != null) ...[
                          const SizedBox(height: 10),
                          _DetailRowItem(
                            label: 'Cancelled On',
                            value: booking.cancelledAt!.split('T').first,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (booking.canCancel)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  border: Border(
                    top: BorderSide(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: provider.isSubmitting
                        ? null
                        : () => _confirmAndCancel(booking),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Cancel Booking'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRowItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRowItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
