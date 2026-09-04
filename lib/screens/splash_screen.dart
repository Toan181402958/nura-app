import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import '../localization/localization_service.dart';
import 'main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _orbController;
  int _taglineIndex = 0;
  final List<String> _taglineKeys = [
    'tagline_1',
    'tagline_2',
    'tagline_3',
  ];

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    final bool hasCompleted = StorageService.instance.hasCompletedOnboarding;
    if (hasCompleted) {
      // Returning user: show splash for 1.8s then auto navigate to MainNavigation
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const MainNavigation(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      });
    } else {
      // Rotate taglines every 4 seconds for new onboarding user
      Future.doWhile(() async {
        await Future.delayed(const Duration(seconds: 4));
        if (!mounted) return false;
        setState(() {
          _taglineIndex = (_taglineIndex + 1) % _taglineKeys.length;
        });
        return true;
      });
    }
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isNewUser = !StorageService.instance.hasCompletedOnboarding;
    final currentTagline = context.tr(_taglineKeys[_taglineIndex]);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B1F),
      body: Stack(
        children: [
          // Pure Smooth Deep Gradient Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0E0B1F),
                    Color(0xFF141125),
                    Color(0xFF0E0B1F),
                  ],
                ),
              ),
            ),
          ),
          // Ambient purple & cyan glow orbs with breathing animation
          Positioned(
            top: -40,
            left: -40,
            child: AnimatedBuilder(
              animation: _orbController,
              builder: (context, child) {
                return Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF8B5CF6).withOpacity(0.12 + 0.05 * _orbController.value),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: -40,
            right: -40,
            child: AnimatedBuilder(
              animation: _orbController,
              builder: (context, child) {
                return Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0DF5E3).withOpacity(0.08 + 0.04 * (1.0 - _orbController.value)),
                  ),
                );
              },
            ),
          ),
          // Main content
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                // Center Glowing Logo & App Title
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0DF5E3).withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'nura_logo_512x512.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF0DF5E3), Color(0xFF8B5CF6)],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text('🌙', style: TextStyle(fontSize: 48)),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'NURA',
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('app_tagline'),
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Color(0xFF0DF5E3),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                if (isNewUser) ...[
                  // Rotating Taglines at bottom
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: SizedBox(
                      height: 28,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: Text(
                          currentTagline,
                          key: ValueKey<String>(currentTagline),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            textStyle: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              shadows: [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Dot Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_taglineKeys.length, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _taglineIndex == index ? 16 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _taglineIndex == index
                              ? const Color(0xFF0DF5E3)
                              : Colors.white38,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 32),
                  // Begin Journey Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: ElevatedButton(
                      onPressed: () async {
                        await StorageService.instance.completeOnboarding();
                        if (context.mounted) {
                          Navigator.of(context).pushReplacement(
                            PageRouteBuilder(
                              pageBuilder: (context, animation, secondaryAnimation) =>
                                  const MainNavigation(),
                              transitionsBuilder:
                                  (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              transitionDuration: const Duration(milliseconds: 600),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0DF5E3),
                        foregroundColor: const Color(0xFF0E0B1F),
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 8,
                        shadowColor: const Color(0xFF0DF5E3).withOpacity(0.4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            context.tr('begin_journey'),
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Returning user: Gentle Loading pulse indicator
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0DF5E3)),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
                const Spacer(flex: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
