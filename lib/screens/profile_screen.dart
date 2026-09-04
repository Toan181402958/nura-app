import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_card.dart';
import '../services/storage_service.dart';
import '../models/user_data.dart';
import '../localization/localization_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loggedMoodKey;
  String? _loggedMoodEmoji;

  void _editUserName(BuildContext context, String currentName) {
    final textController = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF141125),
          title: Text(
            context.tr('edit_name'),
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          content: TextField(
            controller: textController,
            style: GoogleFonts.nunito(textStyle: const TextStyle(color: Colors.white)),
            autofocus: true,
            decoration: InputDecoration(
              hintText: context.tr('enter_preferred_name'),
              hintStyle: GoogleFonts.nunito(textStyle: const TextStyle(color: Colors.white30)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF0DF5E3))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                context.tr('cancel'),
                style: GoogleFonts.nunito(textStyle: const TextStyle(color: Colors.white38)),
              ),
            ),
            TextButton(
              onPressed: () {
                final name = textController.text.trim();
                if (name.isNotEmpty) {
                  StorageService.instance.updateName(name);
                }
                Navigator.of(context).pop();
              },
              child: Text(
                context.tr('save'),
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(color: Color(0xFF0DF5E3), fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  void _logMood(BuildContext context, String moodEmoji, String moodKey) {
    final localizedMood = context.tr(moodKey);
    final moodText = "$moodEmoji $localizedMood";
    StorageService.instance.logMood(moodText);
    setState(() {
      _loggedMoodKey = moodKey;
      _loggedMoodEmoji = moodEmoji;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserData>(
      valueListenable: StorageService.instance.userNotifier,
      builder: (context, userData, child) {
        // Achievement states
        final hasFirstStep = userData.totalSessions > 0;
        final has7DayZen = userData.streakDays >= 7;
        final hasNightOwl = userData.totalSessions >= 5;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildAvatarSection(context, userData.name),
              const SizedBox(height: 24),
              _buildStatsRow(context, userData),
              const SizedBox(height: 24),
              _buildBedtimeReminderSection(context, userData),
              const SizedBox(height: 28),
              _buildLanguageSection(context, userData.languageCode),
              const SizedBox(height: 28),
              _buildAchievementsSection(context, hasFirstStep, has7DayZen, hasNightOwl),
              const SizedBox(height: 28),
              _buildMoodCheckInSection(context),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarSection(BuildContext context, String name) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _editUserName(context, name),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.04),
              border: Border.all(color: Colors.white.withOpacity(0.12), width: 2),
            ),
            alignment: Alignment.center,
            child: const Text(
              '🧘',
              style: TextStyle(fontSize: 40),
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _editUserName(context, name),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.edit_rounded, color: Colors.white60, size: 14),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('private_data_badge'),
          style: GoogleFonts.nunito(
            textStyle: const TextStyle(
              color: Color(0xFF0DF5E3),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, UserData userData) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            value: '${userData.totalMinutes}',
            label: context.tr('total_mins'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            value: '${userData.totalSessions}',
            label: context.tr('sessions'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            value: '${userData.streakDays} 🔥',
            label: context.tr('day_streak'),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({required String value, required String label}) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.nunito(
              textStyle: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBedtimeReminderSection(BuildContext context, UserData userData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('bedtime_reminder_title'),
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Switch(
              value: userData.isReminderEnabled,
              activeColor: const Color(0xFF0DF5E3),
              activeTrackColor: const Color(0xFF0DF5E3).withOpacity(0.3),
              inactiveThumbColor: Colors.white38,
              inactiveTrackColor: Colors.white12,
              onChanged: (val) {
                StorageService.instance.updateBedtimeReminder(userData.bedtimeReminder, val);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('bedtime_reminder_desc'),
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.alarm_rounded, color: Color(0xFF8B5CF6), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('reminder_time'),
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                            ),
                          ),
                          Text(
                            userData.bedtimeReminder,
                            style: GoogleFonts.nunito(
                              textStyle: TextStyle(
                                color: userData.isReminderEnabled ? const Color(0xFF0DF5E3) : Colors.white38,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final parts = userData.bedtimeReminder.split(':');
                      final initialHour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 22 : 22;
                      final initialMinute = parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30;

                      final pickedTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: Color(0xFF0DF5E3),
                                surface: Color(0xFF141125),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (pickedTime != null) {
                        final formattedTime =
                            '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
                        StorageService.instance.updateBedtimeReminder(formattedTime, true);
                      }
                    },
                    icon: const Icon(Icons.edit_calendar_rounded, size: 14, color: Color(0xFF0DF5E3)),
                    label: Text(
                      context.tr('change_time'),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Color(0xFF0DF5E3),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('streak_motivation'),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(color: Colors.white54, fontSize: 11, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageSection(BuildContext context, String currentLanguageCode) {
    final languageData = [
      {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇬🇧'},
      {'code': 'es', 'name': 'Spanish', 'native': 'Español', 'flag': '🇪🇸'},
      {'code': 'zh', 'name': 'Chinese', 'native': '中文', 'flag': '🇨🇳'},
      {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'flag': '🇮🇳'},
      {'code': 'ja', 'name': 'Japanese', 'native': '日本語', 'flag': '🇯🇵'},
      {'code': 'ko', 'name': 'Korean', 'native': '한국어', 'flag': '🇰🇷'},
    ];

    final currentLang = languageData.firstWhere(
      (l) => l['code'] == currentLanguageCode,
      orElse: () => languageData.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('language_settings'),
          style: GoogleFonts.nunito(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          onTap: () => _showLanguagePickerModal(context, currentLanguageCode, languageData),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0DF5E3).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.language_rounded, color: Color(0xFF0DF5E3), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('language_settings'),
                      style: GoogleFonts.nunito(
                        textStyle: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          currentLang['flag']!,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentLang['native']!,
                          style: GoogleFonts.nunito(
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (currentLang['native'] != currentLang['name']) ...[
                          const SizedBox(width: 6),
                          Text(
                            '(${currentLang['name']})',
                            style: GoogleFonts.nunito(
                              textStyle: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF0DF5E3), size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLanguagePickerModal(
    BuildContext context,
    String currentLanguageCode,
    List<Map<String, String>> languageData,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141125),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0DF5E3).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.translate_rounded, color: Color(0xFF0DF5E3), size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.tr('language_settings'),
                        style: GoogleFonts.nunito(
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(modalContext).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Language list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: languageData.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lang = languageData[index];
                  final isSelected = lang['code'] == currentLanguageCode;

                  return InkWell(
                    onTap: () {
                      Navigator.of(modalContext).pop();
                      LocalizationService.instance.changeLanguageWithLoading(
                        lang['code']!,
                        flag: lang['flag'],
                        native: lang['native'],
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF0DF5E3).withOpacity(0.12) : Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF0DF5E3).withOpacity(0.6) : Colors.white.withOpacity(0.06),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            lang['flag']!,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang['native']!,
                                  style: GoogleFonts.nunito(
                                    textStyle: TextStyle(
                                      color: isSelected ? const Color(0xFF0DF5E3) : Colors.white,
                                      fontSize: 15,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  lang['name']!,
                                  style: GoogleFonts.nunito(
                                    textStyle: TextStyle(
                                      color: isSelected ? Colors.white70 : Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF0DF5E3),
                              size: 20,
                            )
                          else
                            Icon(
                              Icons.radio_button_unchecked_rounded,
                              color: Colors.white.withOpacity(0.2),
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAchievementsSection(BuildContext context, bool firstStep, bool dayZen, bool nightOwl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('badges_achievements'),
          style: GoogleFonts.nunito(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildBadgeItem(
                emoji: '🌱',
                title: context.tr('badge_first_step'),
                description: context.tr('badge_first_step_desc'),
                unlocked: firstStep,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBadgeItem(
                emoji: '🔥',
                title: context.tr('badge_7day_zen'),
                description: context.tr('badge_7day_zen_desc'),
                unlocked: dayZen,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBadgeItem(
                emoji: '🌙',
                title: context.tr('badge_night_owl'),
                description: context.tr('badge_night_owl_desc'),
                unlocked: nightOwl,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadgeItem({
    required String emoji,
    required String title,
    required String description,
    required bool unlocked,
  }) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.35,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                textStyle: const TextStyle(
                  color: Colors.white38,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodCheckInSection(BuildContext context) {
    final moodOptions = [
      {"emoji": "😌", "key": "mood_peaceful"},
      {"emoji": "😊", "key": "mood_happy"},
      {"emoji": "😐", "key": "mood_neutral"},
      {"emoji": "😔", "key": "mood_stressed"},
      {"emoji": "😴", "key": "mood_exhausted"},
    ];

    final statusText = _loggedMoodKey != null
        ? context.tr('mood_logged_status', params: {'mood': '$_loggedMoodEmoji ${context.tr(_loggedMoodKey!)}'})
        : context.tr('mood_default_status');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('mood_check_in'),
          style: GoogleFonts.nunito(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                context.tr('mood_question'),
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: moodOptions.map((opt) {
                  return InkWell(
                    onTap: () => _logMood(context, opt["emoji"]!, opt["key"]!),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.02),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        opt["emoji"]!,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                statusText,
                style: GoogleFonts.nunito(
                  textStyle: const TextStyle(
                    color: Color(0xFF0DF5E3),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
