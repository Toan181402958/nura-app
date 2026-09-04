import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_data.dart';
import '../localization/localization_service.dart';

class StorageService {
  static const String _key = 'nura_local_db';
  static final StorageService instance = StorageService._internal();

  StorageService._internal();

  final ValueNotifier<UserData> userNotifier = ValueNotifier<UserData>(UserData.initial());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString(_key);
    if (dataString != null) {
      userNotifier.value = UserData.fromJsonString(dataString);
    } else {
      final initialLang = LocalizationService.getDeviceSupportedLanguage();
      final initialData = UserData.initial(languageCode: initialLang);
      await save(initialData);
    }
  }

  Future<void> save(UserData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, data.toJsonString());
    // Assign a new copy to force ValueNotifier to trigger notifications
    userNotifier.value = UserData.fromJson(data.toJson());
  }

  Future<void> updateName(String newName) async {
    final current = userNotifier.value;
    current.name = newName;
    await save(current);
  }

  Future<void> addSession(int minutes) async {
    final current = userNotifier.value;
    current.totalMinutes += minutes;
    current.totalSessions += 1;

    final today = DateTime.now();
    if (current.lastSessionDate != null) {
      final difference = DateTime(today.year, today.month, today.day)
          .difference(DateTime(current.lastSessionDate!.year, current.lastSessionDate!.month, current.lastSessionDate!.day))
          .inDays;
      if (difference == 1) {
        current.streakDays += 1;
      } else if (difference > 1) {
        current.streakDays = 1;
      }
    } else {
      current.streakDays = 1;
    }
    current.lastSessionDate = today;

    await save(current);
  }

  Future<void> logMood(String mood) async {
    final current = userNotifier.value;
    current.loggedMoods.add(MoodLog(date: DateTime.now(), mood: mood));
    await save(current);
  }

  Future<void> updateLanguage(String languageCode) async {
    final current = userNotifier.value;
    current.languageCode = languageCode;
    await save(current);
  }

  Future<void> updateBedtimeReminder(String time, bool isEnabled) async {
    final current = userNotifier.value;
    current.bedtimeReminder = time;
    current.isReminderEnabled = isEnabled;
    await save(current);
  }

  bool get hasCompletedOnboarding => userNotifier.value.hasCompletedOnboarding;

  Future<void> completeOnboarding() async {
    final current = userNotifier.value;
    current.hasCompletedOnboarding = true;
    await save(current);
  }
}
