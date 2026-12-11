import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/service_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';
import '../../repositories/service_repository.dart';
import '../../routes/app_routes.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/service_card.dart';

class AllServicesScreen extends StatefulWidget {
  const AllServicesScreen({super.key});

  @override
  State<AllServicesScreen> createState() => _AllServicesScreenState();
}

class _AllServicesScreenState extends State<AllServicesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<ServiceProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(ServiceModel service) {
    Navigator.of(context).pushNamed(
      AppRoutes.serviceDetails,
      arguments: service,
    );
  }

  void _bookService(ServiceModel service) {
    context.read<BookingProvider>().startBookingForService(service);
    Navigator.of(context).pushNamed(AppRoutes.dateSelection);
  }

  String _sortLabel(ServiceSortOption option) {
    switch (option) {
      case ServiceSortOption.featuredFirst:
        return 'Featured';
      case ServiceSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ServiceSortOption.priceHighToLow:
        return 'Price: High to Low';
      case ServiceSortOption.alphabeticalAZ:
        return 'Name: A to Z';
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = context.watch<ServiceProvider>();
    final services = serviceProvider.filteredServices;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Services'),
        actions: [
          PopupMenuButton<ServiceSortOption>(
            tooltip: 'Sort services',
            initialValue: serviceProvider.sortOption,
            onSelected: serviceProvider.setSortOption,
            icon: const Icon(Icons.sort_rounded),
            itemBuilder: (_) => ServiceSortOption.values.map((option) {
              return PopupMenuItem(
                value: option,
                child: Row(
                  children: [
                    if (serviceProvider.sortOption == option)
                      const Icon(Icons.check_rounded, size: 18)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    Text(_sortLabel(option)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: serviceProvider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search services by name or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              serviceProvider.setSearchQuery('');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: serviceProvider.categories.map((cat) {
                    return ChoiceChip(
                      label: Text(cat),
                      selected: serviceProvider.selectedCategory == cat,
                      onSelected: (_) => serviceProvider.setCategory(cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${services.length} service${services.length == 1 ? '' : 's'} available',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Sorted by ${_sortLabel(serviceProvider.sortOption)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: serviceProvider.errorMessage != null && services.isEmpty
                ? ErrorStateWidget(
                    message: serviceProvider.errorMessage!,
                    onRetry: serviceProvider.loadServices,
                  )
                : services.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.cleaning_services_outlined,
                        title: 'No services found',
                        message:
                            'Try clearing your search term or switching category filters.',
                        actionLabel: 'Reset Filters',
                        onAction: () {
                          _searchController.clear();
                          serviceProvider.clearFilters();
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: services.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final service = services[index];
                          return ServiceCard(
                            service: service,
                            onTapDetails: () => _openDetails(service),
                            onBookNow: () => _bookService(service),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
