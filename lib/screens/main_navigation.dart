import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'home_screen.dart';
import 'sounds_screen.dart';
import 'sleep_screen.dart';
import 'profile_screen.dart';
import 'timer_screen.dart';
import '../widgets/ads/admob_banner.dart';
import '../localization/localization_service.dart';

class MainNavigation extends StatefulWidget {
  static final ValueNotifier<int> activeTabNotifier = ValueNotifier<int>(0);

  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    MainNavigation.activeTabNotifier.value = 0;
    MainNavigation.activeTabNotifier.addListener(_onTabNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  void dispose() {
    MainNavigation.activeTabNotifier.removeListener(_onTabNotification);
    super.dispose();
  }

  void _onTabNotification() {
    setState(() {
      _selectedIndex = MainNavigation.activeTabNotifier.value;
    });
  }

  void _onItemTapped(int index) {
    MainNavigation.activeTabNotifier.value = index;
  }

  void _startMeditateSession() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => TimerScreen(
          sessionTitle: context.tr('quick_meditate'),
          durationMinutes: 5,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic)),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLanguageNotifier,
      builder: (context, currentLang, _) {
        final screens = [
          HomeScreen(key: ValueKey('home_$currentLang')),
          SoundsScreen(key: ValueKey('sounds_$currentLang')),
          SleepScreen(key: ValueKey('sleep_$currentLang')),
          ProfileScreen(key: ValueKey('profile_$currentLang')),
        ];

        return UpgradeAlert(
          dialogStyle: UpgradeDialogStyle.material,
          upgrader: Upgrader(
            durationUntilAlertAgain: const Duration(days: 1),
          ),
          child: Scaffold(
          backgroundColor: const Color(0xFF0E0B1F),
          body: Stack(
            children: [
              Positioned(
                top: 200,
                left: -150,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF8B5CF6).withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: 200,
                right: -150,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0DF5E3).withOpacity(0.04),
                  ),
                ),
              ),
              SafeArea(
                child: IndexedStack(
                  key: ValueKey('indexed_stack_$currentLang'),
                  index: _selectedIndex,
                  children: screens,
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: LocalizationService.instance.isChangingLanguageNotifier,
                builder: (context, isChanging, _) {
                  if (!isChanging) return const SizedBox.shrink();
                  return Container(
                    color: Colors.black.withOpacity(0.55),
                    alignment: Alignment.center,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141125),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF0DF5E3).withOpacity(0.25), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0DF5E3)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (LocalizationService.instance.targetLanguageFlag != null) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  LocalizationService.instance.targetLanguageFlag!,
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  LocalizationService.instance.targetLanguageNative ?? '',
                                  style: GoogleFonts.nunito(
                                    textStyle: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            context.tr('applying_language'),
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AdMobBanner(),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF141125),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withOpacity(0.08),
                      width: 1,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(0, Icons.home_rounded, context.tr('nav_home')),
                        _buildNavItem(1, Icons.volume_up_rounded, context.tr('nav_sounds')),
                        _buildCenterNavItem(),
                        _buildNavItem(2, Icons.dark_mode_rounded, context.tr('nav_sleep')),
                        _buildNavItem(3, Icons.person_rounded, context.tr('nav_profile')),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? const Color(0xFF0DF5E3) : Colors.white38;

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.nunito(
                textStyle: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterNavItem() {
    return InkWell(
      onTap: _startMeditateSession,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [
              Color(0xFF8B5CF6),
              Color(0xFF0DF5E3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0DF5E3).withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
            )
          ],
        ),
        child: const Icon(
          Icons.self_improvement_rounded,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}
