import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/sleep_story.dart';
import '../widgets/glass_card.dart';
import '../widgets/wave_visualizer.dart';
import '../config/ad_config.dart';
import '../services/ad_service.dart';
import '../localization/localization_service.dart';
import 'timer_screen.dart';

class StoryDetailScreen extends StatefulWidget {
  final SleepStory story;

  const StoryDetailScreen({
    super.key,
    required this.story,
  });

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isPlayingAudio = false;
  bool _isTtsSpeaking = false;
  int _currentSpeakingIndex = -1;
  final double _speechRate = 0.38; // Relaxing slow speech rate

  bool _isUnlocked = false;
  double _fontSize = 15.0;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _isUnlocked = AdConfig.hideAds ? true : !widget.story.isPremium;
    _initAudio();
    _initTts();
  }

  Future<void> _initAudio() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setSource(UrlSource(widget.story.audioUrl));

      _audioPlayer.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duration = d);
      });

      _audioPlayer.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      });

      if (_isUnlocked) {
        await _audioPlayer.resume();
        if (mounted) setState(() => _isPlayingAudio = true);
      }
    } catch (e) {
      debugPrint("Audio init error: $e");
    }
  }

  Future<void> _initTts() async {
    try {
      final currentLang = LocalizationService.instance.currentLanguage;
      await _flutterTts.setLanguage(widget.story.ttsLanguageCode(currentLang));
      await _flutterTts.setSpeechRate(_speechRate);
      await _flutterTts.setPitch(0.95);
      await _flutterTts.setVolume(1.0);

      _flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            _isTtsSpeaking = true;
          });
        }
      });

      _flutterTts.setCompletionHandler(() {
        final currentLang = LocalizationService.instance.currentLanguage;
        final paragraphs = widget.story.paragraphs(currentLang);
        if (_currentSpeakingIndex < paragraphs.length - 1) {
          _speakParagraph(_currentSpeakingIndex + 1);
        } else {
          if (mounted) {
            setState(() {
              _isTtsSpeaking = false;
              _currentSpeakingIndex = -1;
            });
          }
        }
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint("TTS error: $msg");
        if (mounted) {
          setState(() {
            _isTtsSpeaking = false;
            _currentSpeakingIndex = -1;
          });
        }
      });
    } catch (e) {
      debugPrint("TTS init error: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _speakParagraph(int index) async {
    if (!_isUnlocked) {
      _showUnlockDialog();
      return;
    }

    final currentLang = LocalizationService.instance.currentLanguage;
    final paragraphs = widget.story.paragraphs(currentLang);

    if (index >= 0 && index < paragraphs.length) {
      setState(() {
        _currentSpeakingIndex = index;
        _isTtsSpeaking = true;
      });
      await _flutterTts.setLanguage(widget.story.ttsLanguageCode(currentLang));
      await _flutterTts.speak(paragraphs[index]);
    }
  }

  Future<void> _toggleTtsNarration() async {
    if (!_isUnlocked) {
      _showUnlockDialog();
      return;
    }

    if (_isTtsSpeaking) {
      await _flutterTts.stop();
      if (mounted) {
        setState(() {
          _isTtsSpeaking = false;
          _currentSpeakingIndex = -1;
        });
      }
    } else {
      await _speakParagraph(0);
    }
  }

  void _togglePlayPauseAudio() async {
    if (!_isUnlocked) {
      _showUnlockDialog();
      return;
    }

    if (_isPlayingAudio) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
    if (mounted) {
      setState(() {
        _isPlayingAudio = !_isPlayingAudio;
      });
    }
  }

  void _showUnlockDialog() {
    AdService.instance.showRewardedAd(
      onRewardClaimed: () {
        if (mounted) {
          setState(() {
            _isUnlocked = true;
            _isPlayingAudio = true;
          });
          _audioPlayer.resume();
        }
      },
    );
  }

  void _openTimerScreen() {
    final currentLang = LocalizationService.instance.currentLanguage;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TimerScreen(
          sessionTitle: "📖 ${widget.story.title(currentLang)}",
          durationMinutes: widget.story.durationMinutes,
          audioUrl: widget.story.audioUrl,
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes;
    final secs = d.inSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentLang = LocalizationService.instance.currentLanguage;
    final story = widget.story;
    final primaryColor = story.gradientColors.first;
    final paragraphs = story.paragraphs(currentLang);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B1F),
      body: CustomScrollView(
        slivers: [
          // Header Silver AppBar with Gradient Background
          SliverAppBar(
            expandedHeight: 240.0,
            pinned: true,
            backgroundColor: primaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.timer_outlined, color: Colors.white),
                onPressed: _openTimerScreen,
                tooltip: context.tr('open_sleep_timer_tooltip'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: story.gradientColors,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          story.icon,
                          style: const TextStyle(fontSize: 36),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            story.category(currentLang),
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (story.isPremium) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '👑 ${context.tr('premium')}',
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      story.title(currentLang),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${story.narrator(currentLang)} · ${story.durationMinutes} ${context.tr('mins')}',
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Story Body & Audio Control Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Voice Narration (TTS) Card
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _toggleTtsNarration,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isTtsSpeaking ? const Color(0xFF8B5CF6) : const Color(0xFF0DF5E3),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isTtsSpeaking ? const Color(0xFF8B5CF6) : const Color(0xFF0DF5E3)).withOpacity(0.3),
                                  blurRadius: 12,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isTtsSpeaking ? Icons.stop_rounded : Icons.record_voice_over_rounded,
                              color: _isTtsSpeaking ? Colors.white : const Color(0xFF0E0B1F),
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isTtsSpeaking ? context.tr('ai_voice_reading') : context.tr('ai_voice_idle'),
                                style: GoogleFonts.nunito(
                                  textStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isTtsSpeaking
                                    ? context.tr('ai_voice_status', params: {
                                        'current': _currentSpeakingIndex + 1,
                                        'total': paragraphs.length,
                                      })
                                    : context.tr('ai_voice_tap_start'),
                                style: GoogleFonts.nunito(
                                  textStyle: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_isTtsSpeaking) WaveVisualizer(isPlaying: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Background Ambient Sound Bar
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            _isPlayingAudio ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                            color: const Color(0xFF0DF5E3),
                            size: 22,
                          ),
                          onPressed: _togglePlayPauseAudio,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('bg_music_status', params: {
                              'status': _isPlayingAudio ? context.tr('status_on') : context.tr('status_off'),
                            }),
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ),
                        ),
                        Text(
                          _formatDuration(_position) + (_duration.inSeconds > 0 ? ' / ${_formatDuration(_duration)}' : ''),
                          style: GoogleFonts.nunito(
                            textStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Reader Settings Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('story_content'),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, color: Colors.white60, size: 18),
                            onPressed: () {
                              if (_fontSize > 12) setState(() => _fontSize -= 1);
                            },
                          ),
                          Text(
                            'Aa',
                            style: TextStyle(color: Colors.white70, fontSize: _fontSize),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.white60, size: 18),
                            onPressed: () {
                              if (_fontSize < 22) setState(() => _fontSize += 1);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Story Paragraphs Container (Highlight active TTS paragraph)
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: paragraphs.asMap().entries.map((entry) {
                        final index = entry.key;
                        final para = entry.value;
                        final isHighlighted = index == _currentSpeakingIndex;

                        return GestureDetector(
                          onTap: () => _speakParagraph(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(bottom: 16.0),
                            padding: isHighlighted
                                ? const EdgeInsets.all(12)
                                : EdgeInsets.zero,
                            decoration: BoxDecoration(
                              color: isHighlighted
                                  ? const Color(0xFF8B5CF6).withOpacity(0.18)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isHighlighted
                                  ? Border.all(color: const Color(0xFF0DF5E3).withOpacity(0.5))
                                  : null,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (isHighlighted) ...[
                                  const Padding(
                                    padding: EdgeInsets.only(right: 8.0, top: 4.0),
                                    child: Icon(Icons.volume_up_rounded, color: Color(0xFF0DF5E3), size: 16),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    para,
                                    style: GoogleFonts.nunito(
                                      textStyle: TextStyle(
                                        color: isHighlighted
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.88),
                                        fontSize: _fontSize,
                                        height: 1.7,
                                        fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Start Sleep Timer Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _openTimerScreen,
                      icon: const Icon(Icons.timer, color: Colors.white),
                      label: Text(
                        context.tr('start_sleep_timer_action', params: {'min': story.durationMinutes}),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
