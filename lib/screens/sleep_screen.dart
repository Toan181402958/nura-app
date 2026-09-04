import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/sleep_story.dart';
import '../widgets/glass_card.dart';
import '../localization/localization_service.dart';
import 'story_detail_screen.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  int _sleepTimerDuration = 30;
  String _selectedCategoryKey = "cat_all_stories";

  void _showTimerSettings() {
    showDialog(
      context: context,
      builder: (context) {
        int selected = _sleepTimerDuration;
        final presets = [15, 30, 45, 60, 90];

        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF141125),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.timer_rounded, color: Color(0xFF0DF5E3), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr('sleep_timer_dialog_title'),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.tr('sleep_timer_dialog_desc'),
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Big Counter with +/-
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: selected > 10 ? () => setModalState(() => selected -= 5) : null,
                          icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF0DF5E3), size: 28),
                        ),
                        Text(
                          '$selected ${context.tr('min')}',
                          style: GoogleFonts.nunito(
                            textStyle: const TextStyle(
                              color: Color(0xFF0DF5E3),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: selected < 180 ? () => setModalState(() => selected += 5) : null,
                          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF0DF5E3), size: 28),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Quick Preset Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: presets.map((min) {
                      final isSelected = selected == min;
                      return ChoiceChip(
                        label: Text('$min ${context.tr('min')}'),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) setModalState(() => selected = min);
                        },
                        selectedColor: const Color(0xFF0DF5E3),
                        backgroundColor: Colors.white.withOpacity(0.04),
                        labelStyle: GoogleFonts.nunito(
                          textStyle: TextStyle(
                            color: isSelected ? const Color(0xFF0E0B1F) : Colors.white70,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.08),
                          ),
                        ),
                        showCheckmark: false,
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    context.tr('cancel'),
                    style: GoogleFonts.nunito(textStyle: const TextStyle(color: Colors.white38)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _sleepTimerDuration = selected;
                    });
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF141125),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF0DF5E3), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                context.tr('sleep_timer_set_toast', params: {'min': _sleepTimerDuration}),
                                style: GoogleFonts.nunito(
                                  textStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0DF5E3),
                    foregroundColor: const Color(0xFF0E0B1F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: Text(
                    context.tr('confirm'),
                    style: GoogleFonts.nunito(
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              ],
            );
          },
        );
      },
    );
  }

  void _openStoryDetail(SleepStory story) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StoryDetailScreen(story: story),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLang = LocalizationService.instance.currentLanguage;
    final featuredStory = sampleSleepStories.first;

    final categories = [
      "cat_all_stories",
      "cat_nature_stories",
      "cat_journey_stories",
      "cat_cosmic_stories",
      "cat_culture_stories",
    ];

    final filteredStories = sampleSleepStories.where((s) {
      if (_selectedCategoryKey == "cat_all_stories") return true;
      return s.categoryKey == _selectedCategoryKey;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),
          _buildFeaturedStoryCard(context, featuredStory, currentLang),
          const SizedBox(height: 24),
          _buildCategoryFilter(context, categories),
          const SizedBox(height: 16),
          _buildSectionTitle(context.tr('sleep_stories_list', params: {'count': filteredStories.length})),
          const SizedBox(height: 12),
          _buildStoryGrid(context, filteredStories, currentLang),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('sleep_sanctuary'),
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
                context.tr('sleep_sanctuary_sub'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: _showTimerSettings,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_rounded, size: 15, color: Color(0xFF0DF5E3)),
                const SizedBox(width: 6),
                Text(
                  '${_sleepTimerDuration}m',
                  style: GoogleFonts.nunito(
                    textStyle: const TextStyle(
                      color: Color(0xFF0DF5E3),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedStoryCard(BuildContext context, SleepStory story, String currentLang) {
    return GlassCard(
      onTap: () => _openStoryDetail(story),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.3),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              context.tr('featured_story_badge'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Color(0xFFC4B5FD),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(story.icon, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title(currentLang),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${story.narrator(currentLang)} · ${story.durationMinutes} ${context.tr('mins')}',
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            story.subtitle(currentLang),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openStoryDetail(story),
              icon: const Icon(Icons.menu_book_rounded, color: Color(0xFF0E0B1F)),
              label: Text(
                '${context.tr('read_and_listen')} ${story.isPremium ? " (👑 ${context.tr('premium')})" : ""}',
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0DF5E3),
                foregroundColor: const Color(0xFF0E0B1F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context, List<String> categories) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((catKey) {
          final isSelected = _selectedCategoryKey == catKey;
          final label = context.tr(catKey);

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategoryKey = catKey;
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.nunito(
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStoryGrid(BuildContext context, List<SleepStory> stories, String currentLang) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stories.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final story = stories[index];
        return GlassCard(
          padding: const EdgeInsets.all(14),
          onTap: () => _openStoryDetail(story),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: story.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  story.icon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            story.title(currentLang),
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        if (story.isPremium) ...[
                          const SizedBox(width: 6),
                          const Text('👑', style: TextStyle(fontSize: 11)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${story.narrator(currentLang)} · ${story.durationMinutes} ${context.tr('mins')}',
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      story.subtitle(currentLang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF0DF5E3), size: 16),
            ],
          ),
        );
      },
    );
  }
}
