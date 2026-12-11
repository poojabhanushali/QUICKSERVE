import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'features/booking/booking_review_screen.dart';
import 'features/booking/booking_success_screen.dart';
import 'features/booking/date_selection_screen.dart';
import 'features/booking/time_slot_selection_screen.dart';
import 'features/bookings/booking_details_screen.dart';
import 'features/home/main_shell.dart';
import 'features/services/all_services_screen.dart';
import 'features/services/service_details_screen.dart';
import 'features/splash/splash_screen.dart';
import 'models/booking_model.dart';
import 'models/service_model.dart';
import 'providers/booking_provider.dart';
import 'providers/service_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/booking_repository.dart';
import 'repositories/service_repository.dart';
import 'repositories/time_slot_repository.dart';
import 'routes/app_routes.dart';

class QuickServeApp extends StatelessWidget {
  final DatabaseHelper? dbHelper;
  final ThemeProvider? themeProvider;
  final Duration splashDelay;

  const QuickServeApp({
    super.key,
    this.dbHelper,
    this.themeProvider,
    this.splashDelay = const Duration(milliseconds: 1400),
  });

  @override
  Widget build(BuildContext context) {
    final helper = dbHelper ?? DatabaseHelper.instance;
    final serviceRepository = ServiceRepository(helper);
    final timeSlotRepository = TimeSlotRepository(helper);
    final bookingRepository = BookingRepository(helper);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(
          value: themeProvider ?? (ThemeProvider()..loadPreferences()),
        ),
        ChangeNotifierProvider<ServiceProvider>(
          create: (_) => ServiceProvider(serviceRepository),
        ),
        ChangeNotifierProvider<BookingProvider>(
          create: (_) => BookingProvider(
            bookingRepository,
            timeSlotRepository,
            helper,
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: theme.themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case AppRoutes.splash:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => SplashScreen(
                      autoNavigateDelay: splashDelay,
                    ),
                  );
                case AppRoutes.mainShell:
                  final tabIndex =
                      settings.arguments is int ? settings.arguments as int : 0;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => MainShellScreen(initialIndex: tabIndex),
                  );
                case AppRoutes.allServices:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const AllServicesScreen(),
                  );
                case AppRoutes.serviceDetails:
                  final service = settings.arguments as ServiceModel;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ServiceDetailsScreen(service: service),
                  );
                case AppRoutes.dateSelection:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const DateSelectionScreen(),
                  );
                case AppRoutes.timeSlotSelection:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const TimeSlotSelectionScreen(),
                  );
                case AppRoutes.bookingReview:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const BookingReviewScreen(),
                  );
                case AppRoutes.bookingSuccess:
                  final booking = settings.arguments as BookingModel;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => BookingSuccessScreen(booking: booking),
                  );
                case AppRoutes.bookingDetails:
                  final booking = settings.arguments as BookingModel;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => BookingDetailsScreen(
                      initialBooking: booking,
                    ),
                  );
                default:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const MainShellScreen(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
