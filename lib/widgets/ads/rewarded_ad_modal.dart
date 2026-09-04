import 'package:flutter/material.dart';
import '../../services/ad_service.dart';

class RewardedAdModal extends StatelessWidget {
  final String soundName;
  final VoidCallback onRewardClaimed;

  const RewardedAdModal({
    super.key,
    required this.soundName,
    required this.onRewardClaimed,
  });

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdService.instance.showRewardedAd(
        onRewardClaimed: onRewardClaimed,
      );
    });
    return const SizedBox.shrink();
  }
}
