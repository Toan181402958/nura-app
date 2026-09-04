import 'package:flutter/widgets.dart';
import 'app_translations.dart';
import '../services/storage_service.dart';

class LocalizationService {
  static final LocalizationService instance = LocalizationService._internal();

  LocalizationService._internal();

  static const List<String> supportedLanguages = ['en', 'es', 'zh', 'hi', 'ja', 'ko'];

  static String getDeviceSupportedLanguage([Locale? customLocale]) {
    try {
      final locale = customLocale ?? WidgetsBinding.instance.platformDispatcher.locale;
      final langCode = locale.languageCode.toLowerCase();
      if (supportedLanguages.contains(langCode)) {
        return langCode;
      }
    } catch (_) {}
    return 'en';
  }

  final ValueNotifier<String> currentLanguageNotifier = ValueNotifier<String>('en');
  final ValueNotifier<bool> isChangingLanguageNotifier = ValueNotifier<bool>(false);
  String? targetLanguageFlag;
  String? targetLanguageNative;

  String get currentLanguage => currentLanguageNotifier.value;

  void init() {
    final userLanguage = StorageService.instance.userNotifier.value.languageCode;
    currentLanguageNotifier.value = userLanguage.isNotEmpty ? userLanguage : 'en';

    StorageService.instance.userNotifier.addListener(() {
      final updatedLang = StorageService.instance.userNotifier.value.languageCode;
      if (updatedLang.isNotEmpty && updatedLang != currentLanguageNotifier.value) {
        currentLanguageNotifier.value = updatedLang;
      }
    });
  }

  Future<void> changeLanguage(String languageCode) async {
    if (currentLanguageNotifier.value != languageCode) {
      currentLanguageNotifier.value = languageCode;
      await StorageService.instance.updateLanguage(languageCode);
    }
  }

  Future<void> changeLanguageWithLoading(String languageCode, {String? flag, String? native}) async {
    if (currentLanguageNotifier.value == languageCode) return;
    targetLanguageFlag = flag;
    targetLanguageNative = native;
    isChangingLanguageNotifier.value = true;

    await Future.delayed(const Duration(milliseconds: 350));
    await changeLanguage(languageCode);
    await Future.delayed(const Duration(milliseconds: 150));
    isChangingLanguageNotifier.value = false;
  }

  String translate(String key, {Map<String, dynamic>? params}) {
    final lang = currentLanguageNotifier.value;
    final dict = AppTranslations.values[lang] ?? AppTranslations.values['en']!;
    var text = dict[key] ?? AppTranslations.values['en']?[key] ?? key;

    if (params != null) {
      params.forEach((paramKey, paramValue) {
        text = text.replaceAll('{$paramKey}', paramValue.toString());
      });
    }

    return text;
  }

  static String tr(String key, {Map<String, dynamic>? params}) {
    return instance.translate(key, params: params);
  }
}

extension AppLocalizationExtension on BuildContext {
  String tr(String key, {Map<String, dynamic>? params}) {
    return LocalizationService.instance.translate(key, params: params);
  }
}
