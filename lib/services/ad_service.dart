import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';

class AdService with WidgetsBindingObserver {
  static final AdService instance = AdService._internal();

  AdService._internal();

  bool _isInitialized = false;

  InterstitialAd? _interstitialAd;
  bool _isLoadingInterstitial = false;
  DateTime? _lastInterstitialTime;

  RewardedAd? _rewardedAd;
  bool _isLoadingRewarded = false;

  AppOpenAd? _appOpenAd;
  bool _isShowingAppOpenAd = false;
  DateTime? _appOpenLoadTime;

  Future<void> init() async {
    if (_isInitialized || AdConfig.hideAds) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      WidgetsBinding.instance.addObserver(this);
      debugPrint("AdService initialized successfully.");

      // Preload Interstitial, Rewarded, and App Open Ads
      loadInterstitialAd();
      loadRewardedAd();
      loadAppOpenAd();
    } catch (e) {
      debugPrint("AdService init error: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      showAppOpenAdIfAvailable();
    }
  }

  // --- INTERSTITIAL AD ---
  void loadInterstitialAd() {
    if (AdConfig.hideAds || _isLoadingInterstitial || _interstitialAd != null) return;

    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("InterstitialAd loaded.");
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint("InterstitialAd failed to load: $error");
          _interstitialAd = null;
          _isLoadingInterstitial = false;
        },
      ),
    );
  }

  void showInterstitialAd({VoidCallback? onAdDismissed}) {
    if (AdConfig.hideAds) {
      onAdDismissed?.call();
      return;
    }

    // Frequency Capping: ensure at least 45 seconds between Interstitial Ads
    if (_lastInterstitialTime != null &&
        DateTime.now().difference(_lastInterstitialTime!).inSeconds < 45) {
      debugPrint("InterstitialAd skipped due to frequency capping (<45s).");
      onAdDismissed?.call();
      return;
    }

    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _lastInterstitialTime = DateTime.now();
          loadInterstitialAd();
          onAdDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint("InterstitialAd failed to show: $error");
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
          onAdDismissed?.call();
        },
      );
      _interstitialAd!.show();
    } else {
      debugPrint("InterstitialAd not ready. Executing callback.");
      loadInterstitialAd();
      onAdDismissed?.call();
    }
  }

  // --- REWARDED AD ---
  void loadRewardedAd() {
    if (AdConfig.hideAds || _isLoadingRewarded || _rewardedAd != null) return;

    _isLoadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("RewardedAd loaded.");
          _rewardedAd = ad;
          _isLoadingRewarded = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint("RewardedAd failed to load: $error");
          _rewardedAd = null;
          _isLoadingRewarded = false;
        },
      ),
    );
  }

  void showRewardedAd({
    required VoidCallback onRewardClaimed,
    VoidCallback? onAdDismissed,
  }) {
    if (AdConfig.hideAds) {
      onRewardClaimed();
      onAdDismissed?.call();
      return;
    }

    if (_rewardedAd != null) {
      bool rewardEarned = false;

      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          if (!rewardEarned) {
            onAdDismissed?.call();
          }
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint("RewardedAd failed to show: $error");
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onAdDismissed?.call();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          debugPrint("User earned reward: ${reward.amount} ${reward.type}");
          rewardEarned = true;
          onRewardClaimed();
        },
      );
    } else {
      debugPrint("RewardedAd not ready. Allowing bypass for smooth UX.");
      loadRewardedAd();
      onRewardClaimed();
      onAdDismissed?.call();
    }
  }

  // --- APP OPEN AD ---
  void loadAppOpenAd() {
    if (AdConfig.hideAds) return;

    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _appOpenLoadTime = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          debugPrint("AppOpenAd failed to load: $error");
          _appOpenAd = null;
        },
      ),
    );
  }

  void showAppOpenAdIfAvailable() {
    if (AdConfig.hideAds || _isShowingAppOpenAd) return;

    if (_appOpenAd == null || _isAppOpenAdExpired()) {
      loadAppOpenAd();
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAppOpenAd = true;
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd();
      },
    );

    _appOpenAd!.show();
  }

  bool _isAppOpenAdExpired() {
    if (_appOpenLoadTime == null) return true;
    return DateTime.now().difference(_appOpenLoadTime!).inHours >= 4;
  }
}
