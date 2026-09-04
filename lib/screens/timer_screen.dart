import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import '../widgets/wave_visualizer.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';
import '../localization/localization_service.dart';

class TimerScreen extends StatefulWidget {
  final String sessionTitle;
  final int durationMinutes;
  final String? audioUrl;

  const TimerScreen({
    super.key,
    required this.sessionTitle,
    required this.durationMinutes,
    this.audioUrl,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  late int _totalSeconds;
  late int _secondsRemaining;
  Timer? _timer;
  bool _isPlaying = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.durationMinutes * 60;
    _secondsRemaining = _totalSeconds;
    _startTimer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    final url = widget.audioUrl ?? "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/ocean.mp3";
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      if (_isPlaying) {
        await _audioPlayer.play(UrlSource(url));
      } else {
        await _audioPlayer.setSource(UrlSource(url));
      }
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPlaying) {
        if (_secondsRemaining > 0) {
          setState(() {
            _secondsRemaining--;
          });
        } else {
          _timer?.cancel();
          _onSessionCompleted();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _audioPlayer.resume();
      } else {
        _audioPlayer.pause();
      }
    });
  }

  void _adjustTime(int seconds) {
    setState(() {
      _secondsRemaining = (_secondsRemaining + seconds).clamp(0, 7200); // Max 2 hours
      if (_secondsRemaining > _totalSeconds) {
        _totalSeconds = _secondsRemaining;
      }
    });
  }

  String _formatTime(int totalSecs) {
    final mins = totalSecs ~/ 60;
    final secs = totalSecs % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  // 4-7-8 Breathing Guide calculations based on elapsed seconds
  Map<String, dynamic> _getBreathingInstruction(BuildContext context) {
    final elapsed = _totalSeconds - _secondsRemaining;
    final cycleTime = elapsed % 19; // 4s Inhale + 7s Hold + 8s Exhale

    if (cycleTime < 4) {
      return {
        "text": context.tr('inhale_instruction'),
        "color": const Color(0xFF0DF5E3),
      };
    } else if (cycleTime < 11) {
      return {
        "text": context.tr('hold_instruction'),
        "color": const Color(0xFFF59E0B),
      };
    } else {
      return {
        "text": context.tr('exhale_instruction'),
        "color": const Color(0xFF8B5CF6),
      };
    }
  }

  Future<void> _onSessionCompleted() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    final completedMinutes = (_totalSeconds / 60).round();
    await StorageService.instance.addSession(completedMinutes > 0 ? completedMinutes : 1);
    _showInterstitialAd();
  }

  Future<void> _endSessionEarly() async {
    _timer?.cancel();
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    final elapsedSeconds = _totalSeconds - _secondsRemaining;
    final completedMinutes = (elapsedSeconds / 60).round();
    await StorageService.instance.addSession(completedMinutes > 0 ? completedMinutes : 1);
    _showInterstitialAd();
  }

  void _showInterstitialAd() {
    AdService.instance.showInterstitialAd(
      onAdDismissed: () {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _secondsRemaining / (_totalSeconds > 0 ? _totalSeconds : 1);
    final breathInfo = _getBreathingInstruction(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B1F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              _buildHeader(context),
              const Spacer(),
              _buildTimerCircle(context, progress, breathInfo),
              const SizedBox(height: 32),
              WaveVisualizer(isPlaying: _isPlaying),
              const SizedBox(height: 32),
              _buildTimerControls(),
              const SizedBox(height: 24),
              _buildSoundSelector(context),
              const Spacer(),
              TextButton(
                onPressed: _endSessionEarly,
                child: Text(
                  context.tr('end_session'),
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: _endSessionEarly,
          icon: const Icon(Icons.close, color: Colors.white70),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                widget.sessionTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 10)),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('active_session'),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Color(0xFFC4B5FD),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        const SizedBox(width: 48), // Spacer to balance the close button
      ],
    );
  }

  Widget _buildTimerCircle(BuildContext context, double progress, Map<String, dynamic> breathInfo) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glowing ring decoration
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.transparent,
            boxShadow: [
              BoxShadow(
                color: (breathInfo["color"] as Color).withOpacity(0.08),
                blurRadius: 30,
                spreadRadius: 2,
              )
            ],
          ),
        ),
        // Timer progress indicators
        SizedBox(
          width: 200,
          height: 200,
          child: CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.04),
            valueColor: AlwaysStoppedAnimation<Color>(breathInfo["color"] as Color),
            strokeWidth: 8,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTime(_secondsRemaining),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              child: Text(
                _isPlaying ? breathInfo["text"] as String : context.tr('paused'),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  textStyle: TextStyle(
                    color: _isPlaying ? breathInfo["color"] as Color : Colors.white38,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimerControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSmallAdjustButton(
          label: '-1m',
          onPressed: () => _adjustTime(-60),
        ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: _togglePlayPause,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF141125),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: const Color(0xFF0DF5E3),
              size: 32,
            ),
          ),
        ),
        const SizedBox(width: 24),
        _buildSmallAdjustButton(
          label: '+1m',
          onPressed: () => _adjustTime(60),
        ),
      ],
    );
  }

  Widget _buildSmallAdjustButton({required String label, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.04),
        foregroundColor: Colors.white70,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        minimumSize: Size.zero,
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSoundSelector(BuildContext context) {
    return InkWell(
      onTap: () {
        // Go back and switch tab to sounds
        Navigator.of(context).pop();
        StorageService.instance.logMood("Changed sounds");
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.music_note_rounded, color: Color(0xFF0DF5E3), size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.tr('bg_sound_label', params: {'title': widget.sessionTitle}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              context.tr('change_sound'),
              style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
