import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'services/notification_service.dart';
import 'app/router.dart';
import 'app/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database for Linux/Desktop
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // Initialize notification system
  await NotificationService.init();

  runApp(const TailorApp());
}

class TailorApp extends StatelessWidget {
  const TailorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightScheme, darkScheme) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Tailor App',
          theme: AppTheme.light(
            lightScheme ??
                ColorScheme.fromSeed(
                  seedColor: Colors.blue,
                  brightness: Brightness.light,
                ),
          ),
          darkTheme: AppTheme.dark(
            darkScheme ??
                ColorScheme.fromSeed(
                    seedColor: Colors.blue, brightness: Brightness.dark),
          ),
          themeMode: ThemeMode.system,
          initialRoute: '/',
          onGenerateRoute: AppRouter.generateRoute,
        );
      },
    );
  }
}
