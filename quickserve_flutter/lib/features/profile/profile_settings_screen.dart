import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _confirmClearDemoData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Demo Bookings?'),
        content: const Text(
          'This removes only the sample demo bookings while keeping all bookings you created intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear Demo Data'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final removed = await context.read<BookingProvider>().clearDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          removed == 0
              ? 'No demo bookings were present.'
              : 'Removed $removed demo booking${removed == 1 ? '' : 's'}.',
        ),
      ),
    );
  }

  Future<void> _confirmResetDemoEnvironment(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Demo Environment?'),
        content: const Text(
          'This clears all bookings in SQLite and restores the original 7 services, 7 time slots, and 6 sample demo bookings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset Environment'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final bookingProvider = context.read<BookingProvider>();
    final serviceProvider = context.read<ServiceProvider>();
    await bookingProvider.resetDemoEnvironment();
    await serviceProvider.loadServices();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo environment reset to initial seeded state.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.deepNavy,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.home_repair_service_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppConstants.assignmentCode} · v${AppConstants.appVersion}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${bookingProvider.totalBookingsCount} saved bookings in SQLite',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Appearance & Preferences',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text(
                    'Switch between Light (default) and Dark Material 3 themes',
                  ),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  value: themeProvider.isDarkMode,
                  onChanged: (enabled) {
                    themeProvider.setThemeMode(
                      enabled ? ThemeMode.dark : ThemeMode.light,
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Booking Reminders'),
                  subtitle: const Text(
                    'Store local reminder preference (offline preference only)',
                  ),
                  secondary: const Icon(Icons.notifications_none_rounded),
                  value: themeProvider.bookingRemindersEnabled,
                  onChanged: themeProvider.setBookingReminders,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Demo Data Management',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Clear Demo Data'),
                  subtitle: const Text(
                    'Remove sample demo bookings while keeping your own bookings',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmClearDemoData(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.restart_alt_rounded,
                    color: AppColors.danger,
                  ),
                  title: const Text('Reset Demo Environment'),
                  subtitle: const Text(
                    'Restore original seeded services, slots, and demo bookings',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmResetDemoEnvironment(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'About QuickServe',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.tagline,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'QuickServe is a standalone offline-first Flutter Android application built with SQLite (sqflite) for persistent booking transactions and SharedPreferences for lightweight UI preferences.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Privacy & Permissions: QuickServe requests zero sensitive device permissions (no camera, location, contacts, microphone, SMS, or phone access).',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
