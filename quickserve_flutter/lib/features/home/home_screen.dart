import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/service_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/service_card.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const HomeScreen({super.key, required this.onSwitchTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _homeSearch = '';
  String _homeCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openServiceDetails(ServiceModel service) {
    Navigator.of(context).pushNamed(
      AppRoutes.serviceDetails,
      arguments: service,
    );
  }

  void _startQuickBook(ServiceModel service) {
    context.read<BookingProvider>().startBookingForService(service);
    Navigator.of(context).pushNamed(AppRoutes.dateSelection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final serviceProvider = context.watch<ServiceProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    if (serviceProvider.errorMessage != null &&
        serviceProvider.allServices.isEmpty) {
      return Scaffold(
        body: ErrorStateWidget(
          title: 'Local Database Unavailable',
          message: serviceProvider.errorMessage!,
          onRetry: () {
            serviceProvider.loadServices();
            bookingProvider.loadBookings();
          },
        ),
      );
    }

    final allServices = serviceProvider.allServices;
    final filteredServices = allServices.where((service) {
      final matchesCategory =
          _homeCategory == 'All' || service.category == _homeCategory;
      final q = _homeSearch.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          service.name.toLowerCase().contains(q) ||
          service.description.toLowerCase().contains(q) ||
          service.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    final featuredList = filteredServices.where((s) => s.isFeatured).toList();
    final popularList = filteredServices.where((s) => s.isPopular).toList();
    final upcoming = bookingProvider.nextUpcomingBooking;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isDark ? AppColors.softBlue : AppColors.deepNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.home_repair_service_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                AppConstants.appName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => widget.onSwitchTab(1),
            child: const Text('All Services'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            serviceProvider.loadServices(),
            bookingProvider.loadBookings(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Welcome banner + Quick Book CTA
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.deepNavy,
                borderRadius: BorderRadius.circular(20),
                border: isDark ? Border.all(color: AppColors.darkBorder) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF93C5FD),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trusted Home Services, Scheduled in Seconds',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: allServices.isEmpty
                            ? null
                            : () => _startQuickBook(allServices.first),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.softBlue,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.flash_on_rounded, size: 18),
                        label: const Text('Quick Book'),
                      ),
                      OutlinedButton(
                        onPressed: () => widget.onSwitchTab(2),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          '${bookingProvider.totalBookingsCount} Total Bookings',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Upcoming booking summary & stats
            _UpcomingSummaryCard(
              upcomingCount: bookingProvider.upcomingCount,
              totalCount: bookingProvider.totalBookingsCount,
              nextBookingDate: upcoming == null
                  ? null
                  : BookingDateUtils.formatReadable(upcoming.bookingDate),
              nextBookingService: upcoming?.serviceNameSnapshot,
              nextBookingSlot: upcoming?.timeSlotLabel,
              onOpenBookings: () => widget.onSwitchTab(2),
              onTapUpcoming: upcoming == null
                  ? null
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.bookingDetails,
                        arguments: upcoming,
                      );
                    },
            ),

            const SizedBox(height: 16),

            // Search bar
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _homeSearch = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search home cleaning, AC repair, plumbing...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _homeSearch.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _homeSearch = '');
                        },
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Service categories (wrapped cleanly — no horizontal scroll)
            Text(
              'Categories',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: serviceProvider.categories.map((cat) {
                final selected = _homeCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _homeCategory = cat),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            if (filteredServices.isEmpty)
              EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: 'No matching services',
                message:
                    'No services matched "$_homeSearch" in $_homeCategory.',
                actionLabel: 'Reset Filter',
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _homeSearch = '';
                    _homeCategory = 'All';
                  });
                },
              )
            else if (_homeSearch.trim().isNotEmpty ||
                _homeCategory != 'All') ...[
              _SectionHeader(
                title: 'Matching Services (${filteredServices.length})',
                actionLabel: 'Browse All',
                onAction: () => widget.onSwitchTab(1),
              ),
              const SizedBox(height: 10),
              _ResponsiveServiceList(
                services: filteredServices,
                onTapDetails: _openServiceDetails,
                onBookNow: _startQuickBook,
              ),
            ] else ...[
              _SectionHeader(
                title: 'Featured Services',
                actionLabel: 'See All',
                onAction: () => widget.onSwitchTab(1),
              ),
              const SizedBox(height: 10),
              _ResponsiveServiceList(
                services: featuredList,
                onTapDetails: _openServiceDetails,
                onBookNow: _startQuickBook,
              ),
              const SizedBox(height: 20),
              _SectionHeader(
                title: 'Popular Services',
                actionLabel: 'Explore',
                onAction: () => widget.onSwitchTab(1),
              ),
              const SizedBox(height: 10),
              _ResponsiveServiceList(
                services: popularList,
                onTapDetails: _openServiceDetails,
                onBookNow: _startQuickBook,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UpcomingSummaryCard extends StatelessWidget {
  final int upcomingCount;
  final int totalCount;
  final String? nextBookingService;
  final String? nextBookingDate;
  final String? nextBookingSlot;
  final VoidCallback onOpenBookings;
  final VoidCallback? onTapUpcoming;

  const _UpcomingSummaryCard({
    required this.upcomingCount,
    required this.totalCount,
    required this.nextBookingService,
    required this.nextBookingDate,
    required this.nextBookingSlot,
    required this.onOpenBookings,
    required this.onTapUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTapUpcoming ?? onOpenBookings,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Booking Summary',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '$upcomingCount Upcoming · $totalCount Total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFF60A5FA)
                            : AppColors.softBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (nextBookingService != null) ...[
                Text(
                  'Next: $nextBookingService',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$nextBookingDate · $nextBookingSlot',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ] else ...[
                Text(
                  'No upcoming appointments scheduled yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _ResponsiveServiceList extends StatelessWidget {
  final List<ServiceModel> services;
  final ValueChanged<ServiceModel> onTapDetails;
  final ValueChanged<ServiceModel> onBookNow;

  const _ResponsiveServiceList({
    required this.services,
    required this.onTapDetails,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        if (!isWide) {
          return Column(
            children: [
              for (var i = 0; i < services.length; i++) ...[
                ServiceCard(
                  service: services[i],
                  onTapDetails: () => onTapDetails(services[i]),
                  onBookNow: () => onBookNow(services[i]),
                ),
                if (i < services.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }

        const spacing = 12.0;
        final itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: services.map((service) {
            return SizedBox(
              width: itemWidth,
              child: ServiceCard(
                service: service,
                compact: true,
                onTapDetails: () => onTapDetails(service),
                onBookNow: () => onBookNow(service),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
