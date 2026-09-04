import 'package:flutter/material.dart';
import '../../services/ad_service.dart';

class InterstitialAdModal extends StatelessWidget {
  final VoidCallback onClose;

  const InterstitialAdModal({
    super.key,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdService.instance.showInterstitialAd(onAdDismissed: onClose);
    });
    return const SizedBox.shrink();
  }
}
