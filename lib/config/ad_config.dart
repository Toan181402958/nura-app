import 'dart:io';

class AdConfig {
  /// Cấu hình ẩn/hiện quảng cáo trong toàn bộ ứng dụng.
  /// Đặt `false` để hiển thị các vị trí quảng cáo AdMob.
  static const bool hideAds = false;

  /// Ad Unit ID cho Banner Ad
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-1496211980154828/6596194867';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    return '';
  }

  /// Ad Unit ID cho Interstitial Ad (Quảng cáo toàn màn hình)
  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-1496211980154828/7362376421';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    }
    return '';
  }

  /// Ad Unit ID cho Rewarded Ad (Quảng cáo thưởng)
  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-1496211980154828/8695794922';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    }
    return '';
  }

  /// Ad Unit ID cho App Open Ad (Quảng cáo mở ứng dụng)
  static String get appOpenAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-1496211980154828/8048772139';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/5612586616';
    }
    return '';
  }
}
