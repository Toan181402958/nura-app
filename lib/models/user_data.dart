import 'dart:convert';

class UserData {
  String name;
  int totalMinutes;
  int totalSessions;
  int streakDays;
  DateTime? lastSessionDate;
  List<MoodLog> loggedMoods;
  bool hasCompletedOnboarding;
  String languageCode;
  String bedtimeReminder;
  bool isReminderEnabled;

  UserData({
    required this.name,
    required this.totalMinutes,
    required this.totalSessions,
    required this.streakDays,
    this.lastSessionDate,
    required this.loggedMoods,
    this.hasCompletedOnboarding = false,
    this.languageCode = 'en',
    this.bedtimeReminder = '22:30',
    this.isReminderEnabled = true,
  });

  factory UserData.initial({String languageCode = 'en'}) {
    return UserData(
      name: "Mindful Traveler",
      totalMinutes: 0,
      totalSessions: 0,
      streakDays: 1,
      lastSessionDate: null,
      loggedMoods: [],
      hasCompletedOnboarding: false,
      languageCode: languageCode,
      bedtimeReminder: '22:30',
      isReminderEnabled: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'totalMinutes': totalMinutes,
      'totalSessions': totalSessions,
      'streakDays': streakDays,
      'lastSessionDate': lastSessionDate?.toIso8601String(),
      'loggedMoods': loggedMoods.map((m) => m.toJson()).toList(),
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'languageCode': languageCode,
      'bedtimeReminder': bedtimeReminder,
      'isReminderEnabled': isReminderEnabled,
    };
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    var moodsJson = json['loggedMoods'] as List? ?? [];
    List<MoodLog> moods = moodsJson
        .map((m) => MoodLog.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList();

    return UserData(
      name: json['name'] as String? ?? "Mindful Traveler",
      totalMinutes: json['totalMinutes'] as int? ?? 0,
      totalSessions: json['totalSessions'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 1,
      lastSessionDate: json['lastSessionDate'] != null
          ? DateTime.tryParse(json['lastSessionDate'] as String)
          : null,
      loggedMoods: moods,
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      languageCode: json['languageCode'] as String? ?? 'en',
      bedtimeReminder: json['bedtimeReminder'] as String? ?? '22:30',
      isReminderEnabled: json['isReminderEnabled'] as bool? ?? true,
    );
  }

  String toJsonString() => json.encode(toJson());

  factory UserData.fromJsonString(String source) {
    try {
      return UserData.fromJson(json.decode(source) as Map<String, dynamic>);
    } catch (_) {
      return UserData.initial();
    }
  }
}

class MoodLog {
  final DateTime date;
  final String mood;

  MoodLog({
    required this.date,
    required this.mood,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'mood': mood,
    };
  }

  factory MoodLog.fromJson(Map<String, dynamic> json) {
    return MoodLog(
      date: DateTime.tryParse(json['date'] as String) ?? DateTime.now(),
      mood: json['mood'] as String? ?? "😌 Peaceful",
    );
  }
}
