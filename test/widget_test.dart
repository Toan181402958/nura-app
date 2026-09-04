import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:nura_app/localization/localization_service.dart';
import 'package:nura_app/models/user_data.dart';
import 'package:nura_app/models/sleep_story.dart';

void main() {
  test('LocalizationService translates multi-languages correctly (EN, ES, ZH, HI, JA, KO)', () async {
    // 1. English default
    LocalizationService.instance.currentLanguageNotifier.value = 'en';
    expect(LocalizationService.tr('nav_home'), 'Home');
    expect(LocalizationService.tr('begin_journey'), 'Begin Your Journey');
    expect(LocalizationService.tr('language_settings'), 'Language Settings');
    expect(LocalizationService.tr('bedtime_reminder_title'), 'Bedtime Reminder');
    expect(LocalizationService.tr('sound_tin_roof_rain'), 'Rain on Tin Roof');
    expect(
      LocalizationService.tr('goal_completed', params: {'completed': 10, 'target': 20}),
      '10 of 20 mins completed',
    );

    // 2. Spanish (Español)
    LocalizationService.instance.currentLanguageNotifier.value = 'es';
    expect(LocalizationService.tr('nav_home'), 'Inicio');
    expect(LocalizationService.tr('begin_journey'), 'Comenzar el Viaje');
    expect(LocalizationService.tr('language_settings'), 'Configuración de Idioma');
    expect(LocalizationService.tr('bedtime_reminder_title'), 'Recordatorio de Dormir');
    expect(LocalizationService.tr('sound_tin_roof_rain'), 'Lluvia en Techo de Chapa');

    // 3. Chinese (中文)
    LocalizationService.instance.currentLanguageNotifier.value = 'zh';
    expect(LocalizationService.tr('nav_home'), '首页');
    expect(LocalizationService.tr('begin_journey'), '开启宁静之旅');
    expect(LocalizationService.tr('language_settings'), '语言设置');
    expect(LocalizationService.tr('bedtime_reminder_title'), '就寝提醒');
    expect(LocalizationService.tr('sound_tin_roof_rain'), '铁皮屋顶雨声');

    // 4. Hindi (हिन्दी)
    LocalizationService.instance.currentLanguageNotifier.value = 'hi';
    expect(LocalizationService.tr('nav_home'), 'होम');
    expect(LocalizationService.tr('begin_journey'), 'अपनी यात्रा शुरू करें');
    expect(LocalizationService.tr('language_settings'), 'भाषा सेटिंग्स');
    expect(LocalizationService.tr('bedtime_reminder_title'), 'सोने का समय अनुस्मारक');

    // 5. Japanese (日本語)
    LocalizationService.instance.currentLanguageNotifier.value = 'ja';
    expect(LocalizationService.tr('nav_home'), 'ホーム');
    expect(LocalizationService.tr('begin_journey'), '静寂の旅を始める');
    expect(LocalizationService.tr('language_settings'), '言語設定');
    expect(LocalizationService.tr('bedtime_reminder_title'), '就寝リマインダー');

    // 6. Korean (한국어)
    LocalizationService.instance.currentLanguageNotifier.value = 'ko';
    expect(LocalizationService.tr('nav_home'), '홈');
    expect(LocalizationService.tr('begin_journey'), '여정 시작하기');
    expect(LocalizationService.tr('language_settings'), '언어 설정');
    expect(LocalizationService.tr('bedtime_reminder_title'), '취침 알림');
  });

  test('SleepStory provides multi-language title, subtitle and TTS code', () {
    final story = sampleSleepStories.first;

    expect(story.title('en'), 'Night Train to Aurora');
    expect(story.title('es'), 'Tren Nocturno a la Aurora');
    expect(story.title('zh'), '极光夜行列车');
    expect(story.title('hi'), 'अरोरा की रात की ट्रेन');
    expect(story.title('ja'), 'オーロラ行き夜行列車');
    expect(story.title('ko'), '오로라행 야간열차');

    expect(story.ttsLanguageCode('en'), 'en-US');
    expect(story.ttsLanguageCode('es'), 'es-ES');
    expect(story.ttsLanguageCode('zh'), 'zh-CN');
    expect(story.ttsLanguageCode('hi'), 'hi-IN');
    expect(story.ttsLanguageCode('ja'), 'ja-JP');
    expect(story.ttsLanguageCode('ko'), 'ko-KR');
  });

  test('UserData serialization and deserialization with Bedtime Reminder', () {
    final user = UserData.initial();
    expect(user.bedtimeReminder, '22:30');
    expect(user.isReminderEnabled, true);

    user.bedtimeReminder = '23:00';
    user.isReminderEnabled = false;
    user.languageCode = 'es';
    user.name = 'Alex';

    final jsonString = user.toJsonString();
    final restoredUser = UserData.fromJsonString(jsonString);

    expect(restoredUser.name, 'Alex');
    expect(restoredUser.languageCode, 'es');
    expect(restoredUser.bedtimeReminder, '23:00');
    expect(restoredUser.isReminderEnabled, false);
  });

  test('getDeviceSupportedLanguage matches 6 supported languages or defaults to EN', () {
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('es', 'ES')), 'es');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('zh', 'CN')), 'zh');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('ja', 'JP')), 'ja');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('ko', 'KR')), 'ko');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('hi', 'IN')), 'hi');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('en', 'US')), 'en');
    // Unsupported language (e.g. French, German, Vietnamese) falls back to English ('en')
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('fr', 'FR')), 'en');
    expect(LocalizationService.getDeviceSupportedLanguage(const Locale('de', 'DE')), 'en');
  });
}
