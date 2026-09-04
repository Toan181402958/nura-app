import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_card.dart';
import '../services/storage_service.dart';
import '../models/user_data.dart';
import '../localization/localization_service.dart';
import 'main_navigation.dart';
import 'timer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          _buildQuoteCard(context),
          const SizedBox(height: 16),
          _buildGoalProgressWidget(context),
          const SizedBox(height: 16),
          _buildBreathingHeroCard(context),
          const SizedBox(height: 24),
          _buildQuickSessionsHeader(context),
          const SizedBox(height: 12),
          _buildQuickSessionsRow(context),
          const SizedBox(height: 24),
          _buildNoLoginBanner(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ValueListenableBuilder<UserData>(
      valueListenable: StorageService.instance.userNotifier,
      builder: (context, userData, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('welcome_back'),
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userData.name,
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr('no_notifications')),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    MainNavigation.activeTabNotifier.value = 3; // Navigate to Profile
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '🧘',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuoteCard(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0DF5E3).withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              context.tr('daily_inspiration'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Color(0xFF0DF5E3),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('quote_text'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              context.tr('quote_author'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalProgressWidget(BuildContext context) {
    return ValueListenableBuilder<UserData>(
      valueListenable: StorageService.instance.userNotifier,
      builder: (context, userData, child) {
        const double goalMinutes = 20.0;
        final progress = (userData.totalMinutes / goalMinutes).clamp(0.0, 1.0);
        final percentText = '${(progress * 100).toInt()}%';

        return GlassCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('daily_goal'),
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('goal_completed', params: {
                      'completed': userData.totalMinutes,
                      'target': goalMinutes.toInt(),
                    }),
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0DF5E3)),
                      strokeWidth: 4,
                    ),
                  ),
                  Text(
                    percentText,
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(
                        color: Color(0xFF0DF5E3),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreathingHeroCard(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              context.tr('breathing_technique_title'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Color(0xFFC4B5FD),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('breathing_hero_title'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('breathing_hero_desc'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: _BreathingRingWidget(
              onPressed: () => _startTimer(context, context.tr('breathing_technique_title'), 5),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _startTimer(context, context.tr('breathing_technique_title'), 5),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.06),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.white.withOpacity(0.12)),
                ),
              ),
              child: Text(
                context.tr('start_5min_reset'),
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSessionsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.tr('quick_sessions'),
          style: GoogleFonts.nunito(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            MainNavigation.activeTabNotifier.value = 1; // Go to Sounds
          },
          child: Text(
            context.tr('browse_all'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Color(0xFF0DF5E3),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickSessionsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickCard(
            emoji: '⚡',
            title: context.tr('quick_5m_title'),
            subtitle: context.tr('quick_5m_sub'),
            onTap: () => _startTimer(context, context.tr('quick_5m_title'), 5),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickCard(
            emoji: '🌙',
            title: context.tr('deep_sleep_title'),
            subtitle: context.tr('deep_sleep_sub'),
            onTap: () {
              MainNavigation.activeTabNotifier.value = 2; // Go to Sleep Sanctuary
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickCard(
            emoji: '🎯',
            title: context.tr('focus_flow_title'),
            subtitle: context.tr('focus_flow_sub'),
            onTap: () => _startTimer(context, context.tr('focus_flow_title'), 25),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickCard({
    required String emoji,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoLoginBanner(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('no_login_title'),
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('no_login_desc'),
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startTimer(BuildContext context, String title, int duration) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => TimerScreen(
          sessionTitle: title,
          durationMinutes: duration,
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
}

class _BreathingRingWidget extends StatefulWidget {
  final VoidCallback onPressed;

  const _BreathingRingWidget({required this.onPressed});

  @override
  State<_BreathingRingWidget> createState() => _BreathingRingWidgetState();
}

class _BreathingRingWidgetState extends State<_BreathingRingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  String _breathKey = 'breathe';

  @override
  void initState() {
    super.initState();
    // Replicate 4-7-8 breathing loop logic in animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 19), // 4 + 7 + 8
    )..repeat();

    _scaleAnimation = TweenSequence<double>([
      // Inhale 4s: scale from 1.0 to 1.6
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.6).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 4 / 19,
      ),
      // Hold 7s: hold at 1.6
      TweenSequenceItem(
        tween: ConstantTween<double>(1.6),
        weight: 7 / 19,
      ),
      // Exhale 8s: scale from 1.6 to 1.0
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.6, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 8 / 19,
      ),
    ]).animate(_pulseController);

    _pulseController.addListener(() {
      final value = _pulseController.value;
      if (value < 4 / 19) {
        if (_breathKey != 'inhale') {
          setState(() => _breathKey = 'inhale');
        }
      } else if (value < 11 / 19) {
        if (_breathKey != 'hold') {
          setState(() => _breathKey = 'hold');
        }
      } else {
        if (_breathKey != 'exhale') {
          setState(() => _breathKey = 'exhale');
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          final scale = _scaleAnimation.value;
          return SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulse halo
                Container(
                  width: 76 * scale,
                  height: 76 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0DF5E3).withOpacity(0.12),
                    border: Border.all(
                      color: const Color(0xFF0DF5E3).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                // Inner button
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF161327),
                    border: Border.all(
                      color: const Color(0xFF0DF5E3).withOpacity(0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0DF5E3).withOpacity(0.15),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    context.tr(_breathKey),
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(
                        color: Color(0xFF0DF5E3),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
