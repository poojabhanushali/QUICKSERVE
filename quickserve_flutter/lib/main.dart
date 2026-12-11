import 'package:flutter/material.dart';

import 'app.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeProvider = ThemeProvider();
  await themeProvider.loadPreferences();
  runApp(QuickServeApp(themeProvider: themeProvider));
}
