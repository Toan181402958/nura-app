import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_card.dart';
import '../config/ad_config.dart';
import '../services/ad_service.dart';
import '../localization/localization_service.dart';
import 'timer_screen.dart';

class SoundItem {
  final int id;
  final String nameKey;
  final String category;
  final int durationMinutes;
  final String emoji;
  final bool isPremium;
  final String audioUrl;

  SoundItem({
    required this.id,
    required this.nameKey,
    required this.category,
    required this.durationMinutes,
    required this.emoji,
    required this.isPremium,
    required this.audioUrl,
  });

  String localizedName(BuildContext context) => context.tr(nameKey);
  String localizedDuration(BuildContext context) => "$durationMinutes ${context.tr('min')}";
}

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  final List<SoundItem> _sounds = [
    SoundItem(
      id: 1,
      nameKey: "sound_ocean_waves",
      category: "nature",
      durationMinutes: 15,
      emoji: "🌊",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/ocean.mp3",
    ),
    SoundItem(
      id: 2,
      nameKey: "sound_rain_forest",
      category: "rain",
      durationMinutes: 18,
      emoji: "🌧️",
      isPremium: true,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/rain.mp3",
    ),
    SoundItem(
      id: 3,
      nameKey: "sound_tin_roof_rain",
      category: "rain",
      durationMinutes: 25,
      emoji: "☔",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/rain.mp3",
    ),
    SoundItem(
      id: 4,
      nameKey: "sound_thunderstorm",
      category: "rain",
      durationMinutes: 20,
      emoji: "🌩️",
      isPremium: true,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/thunder.mp3",
    ),
    SoundItem(
      id: 5,
      nameKey: "sound_cozy_fireplace",
      category: "nature",
      durationMinutes: 12,
      emoji: "🔥",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/fireplace.mp3",
    ),
    SoundItem(
      id: 6,
      nameKey: "sound_gentle_wind",
      category: "nature",
      durationMinutes: 10,
      emoji: "💨",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/wind.mp3",
    ),
    SoundItem(
      id: 7,
      nameKey: "sound_pine_forest_wind",
      category: "nature",
      durationMinutes: 20,
      emoji: "🌲",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/wind.mp3",
    ),
    SoundItem(
      id: 8,
      nameKey: "sound_mountain_stream",
      category: "nature",
      durationMinutes: 25,
      emoji: "🏞️",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/stream.mp3",
    ),
    SoundItem(
      id: 9,
      nameKey: "sound_night_crickets",
      category: "nature",
      durationMinutes: 25,
      emoji: "🦗",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/birds.mp3",
    ),
    SoundItem(
      id: 10,
      nameKey: "sound_night_fan",
      category: "noise",
      durationMinutes: 45,
      emoji: "🌀",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/ambient.mp3",
    ),
    SoundItem(
      id: 11,
      nameKey: "sound_brown_noise",
      category: "noise",
      durationMinutes: 30,
      emoji: "🟤",
      isPremium: true,
      audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/ambient.mp3",
    ),
    SoundItem(
      id: 12,
      nameKey: "sound_pink_noise",
      category: "noise",
      durationMinutes: 30,
      emoji: "🌸",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/ambient.mp3",
    ),
    SoundItem(
      id: 13,
      nameKey: "sound_white_noise",
      category: "noise",
      durationMinutes: 30,
      emoji: "⚪",
      isPremium: false,
      audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/ambient.mp3",
    ),
    SoundItem(
      id: 14,
      nameKey: "sound_tibetan_bowl",
      category: "music",
      durationMinutes: 15,
      emoji: "🥣",
      isPremium: true,
      audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/cosmo.mp3",
    ),
  ];

  String _selectedCategory = "all";
  String _searchQuery = "";

  // Mixer Volumes (Mocked)
  double _rainVolume = 0.8;
  double _oceanVolume = 0.5;
  double _fireVolume = 0.0;

  @override
  Widget build(BuildContext context) {
    // Filter logic
    final filteredSounds = _sounds.where((sound) {
      final matchesCategory = _selectedCategory == "all" || sound.category == _selectedCategory;
      final soundName = sound.localizedName(context).toLowerCase();
      final matchesSearch = soundName.contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildSearchBar(context),
          const SizedBox(height: 16),
          _buildCategoryPills(context),
          const SizedBox(height: 16),
          Expanded(
            child: filteredSounds.isEmpty
                ? Center(
                    child: Text(
                      context.tr('no_sounds_found'),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(color: Colors.white38, fontSize: 16),
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: filteredSounds.length,
                    itemBuilder: (context, index) {
                      final sound = filteredSounds[index];
                      return _buildSoundCard(context, sound);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('sound_library'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.tr('sound_library_sub'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _showMixerBottomSheet(context),
          icon: const Icon(Icons.tune_rounded, size: 16, color: Colors.white),
          label: Text(
            context.tr('mixer'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B5CF6).withOpacity(0.3),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        style: GoogleFonts.nunito(textStyle: const TextStyle(color: Colors.white)),
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Colors.white38),
          border: InputBorder.none,
          hintText: context.tr('search_placeholder'),
          hintStyle: GoogleFonts.nunito(
            textStyle: const TextStyle(color: Colors.white30, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPills(BuildContext context) {
    final categories = [
      {"id": "all", "labelKey": "cat_all"},
      {"id": "nature", "labelKey": "cat_nature"},
      {"id": "rain", "labelKey": "cat_rain"},
      {"id": "noise", "labelKey": "cat_noise"},
      {"id": "music", "labelKey": "cat_music"},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat["id"];
          final label = context.tr(cat["labelKey"]!);

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = cat["id"]!;
                  });
                }
              },
              backgroundColor: Colors.white.withOpacity(0.04),
              selectedColor: const Color(0xFF0DF5E3),
              labelStyle: GoogleFonts.nunito(
                textStyle: TextStyle(
                  color: isSelected ? const Color(0xFF0E0B1F) : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.08),
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSoundCard(BuildContext context, SoundItem sound) {
    final soundName = sound.localizedName(context);
    final durationStr = sound.localizedDuration(context);

    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: () => _handleSoundTap(context, sound),
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Text(
                sound.emoji,
                style: const TextStyle(fontSize: 40),
              ),
              const SizedBox(height: 12),
              Text(
                soundName,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                durationStr,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          if (sound.isPremium)
            const Positioned(
              top: 0,
              right: 0,
              child: Text(
                '👑',
                style: TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }

  void _handleSoundTap(BuildContext context, SoundItem sound) {
    final soundName = sound.localizedName(context);

    if (sound.isPremium && !AdConfig.hideAds) {
      AdService.instance.showRewardedAd(
        onRewardClaimed: () {
          _startSession(context, "$soundName (${context.tr('unlocked')})", 30, sound.audioUrl);
        },
      );
    } else {
      _startSession(context, soundName, sound.isPremium ? 30 : sound.durationMinutes, sound.audioUrl);
    }
  }

  void _startSession(BuildContext context, String name, int minutes, String audioUrl) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => TimerScreen(
          sessionTitle: name,
          durationMinutes: minutes,
          audioUrl: audioUrl,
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

  void _showMixerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF141125),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('sound_mixer_title'),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white60),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildMixerTrack(context, "🌧️ ${context.tr('sound_rain_forest')}", _rainVolume, (val) {
                    setModalState(() => _rainVolume = val);
                    setState(() {});
                  }),
                  const SizedBox(height: 12),
                  _buildMixerTrack(context, "🌊 ${context.tr('sound_ocean_waves')}", _oceanVolume, (val) {
                    setModalState(() => _oceanVolume = val);
                    setState(() {});
                  }),
                  const SizedBox(height: 12),
                  _buildMixerTrack(context, "🔥 ${context.tr('sound_cozy_fireplace')}", _fireVolume, (val) {
                    setModalState(() => _fireVolume = val);
                    setState(() {});
                  }),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        context.tr('apply_and_close'),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMixerTrack(BuildContext context, String name, double val, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              val > 0 ? '${(val * 100).toInt()}%' : context.tr('muted'),
              style: GoogleFonts.nunito(
                textStyle: TextStyle(
                  color: val > 0 ? const Color(0xFF0DF5E3) : Colors.white30,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: const Color(0xFF8B5CF6),
            inactiveTrackColor: Colors.white.withOpacity(0.08),
            thumbColor: const Color(0xFF0DF5E3),
            overlayColor: const Color(0xFF0DF5E3).withOpacity(0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
          child: Slider(
            value: val,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
