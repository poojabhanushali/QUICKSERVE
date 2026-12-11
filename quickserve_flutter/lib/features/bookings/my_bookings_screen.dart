import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/booking_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();

    return DefaultTabController(
      length: BookingProvider.bookingTabLabels.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: TabBar(
            isScrollable: false,
            tabs: [
              Tab(text: 'All (${bookingProvider.totalBookingsCount})'),
              Tab(text: 'Upcoming (${bookingProvider.upcomingCount})'),
              Tab(text: 'Completed (${bookingProvider.completedCount})'),
              Tab(text: 'Cancelled (${bookingProvider.cancelledCount})'),
            ],
          ),
        ),
        body: bookingProvider.errorMessage != null &&
                bookingProvider.bookings.isEmpty
            ? ErrorStateWidget(
                message: bookingProvider.errorMessage!,
                onRetry: bookingProvider.loadBookings,
              )
            : TabBarView(
                children: BookingProvider.bookingTabLabels.map((tab) {
                  final items = bookingProvider.bookingsByStatus(tab);
                  if (items.isEmpty) {
                    return EmptyStateWidget(
                      icon: tab == AppConstants.statusCancelled
                          ? Icons.cancel_outlined
                          : Icons.calendar_today_outlined,
                      title: 'No ${tab.toLowerCase()} bookings',
                      message: tab == 'All'
                          ? 'Book a home service to see your scheduled appointments here.'
                          : 'There are currently no $tab bookings in your history.',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: bookingProvider.loadBookings,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = items[index];
                        return BookingCard(
                          booking: booking,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.bookingDetails,
                              arguments: booking,
                            );
                          },
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}
