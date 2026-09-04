import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'services/storage_service.dart';
import 'services/ad_service.dart';
import 'localization/localization_service.dart';
import 'screens/splash_screen.dart';
import 'screens/main_navigation.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await StorageService.instance.init();
  LocalizationService.instance.init();

  // Initialize AdMob in background without blocking startup UI
  AdService.instance.init();

  // Set system UI status bar styles
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0E0B1F),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final bool hasCompletedOnboarding = StorageService.instance.hasCompletedOnboarding;

    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLanguageNotifier,
      builder: (context, currentLang, child) {
        return MaterialApp(
          title: 'NURA',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0E0B1F),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF0DF5E3),
              secondary: Color(0xFF8B5CF6),
              surface: Color(0xFF141125),
            ),
            useMaterial3: true,
          ),
          home: hasCompletedOnboarding ? const MainNavigation() : const SplashScreen(),
        );
      },
    );
  }
}
