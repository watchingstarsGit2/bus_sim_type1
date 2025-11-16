import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import 'supabase_service.dart';

class AdRewardResult {
  final bool success;
  final int? rewardAmount;
  final String? error;

  const AdRewardResult({
    required this.success,
    this.rewardAmount,
    this.error,
  });
}

class AdsService {
  AdsService._();

  static final AdsService _instance = AdsService._();
  static AdsService get instance => _instance;

  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _isShowingAd = false;
  DateTime? _lastAdWatchedTime;

  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();

      final request = AdRequest();
      await _loadRewardedAd(request);
    } catch (e) {
      debugPrint('Error initializing ads: $e');
    }
  }

  Future<void> _loadRewardedAd(AdRequest request) async {
    try {
      final adUnitId = _getAdUnitId();

      await RewardedAd.load(
        adUnitId: adUnitId,
        request: request,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            debugPrint('Rewarded ad loaded successfully');
            _rewardedAd = ad;
            _isAdLoaded = true;
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('Failed to load rewarded ad: $error');
            _rewardedAd = null;
            _isAdLoaded = false;
          },
        ),
      );
    } catch (e) {
      debugPrint('Error loading rewarded ad: $e');
    }
  }

  Future<AdRewardResult> showRewardedAd() async {
    if (_isShowingAd) {
      return const AdRewardResult(
        success: false,
        error: 'Ad is already being shown',
      );
    }

    if (_isAdInCooldown()) {
      final remainingCooldown = AppConstants.adCooldown -
          DateTime.now().difference(_lastAdWatchedTime!);
      return AdRewardResult(
        success: false,
        error: 'Please wait ${remainingCooldown.inMinutes} minutes before watching another ad',
      );
    }

    if (!_isAdLoaded || _rewardedAd == null) {
      await _loadRewardedAd(AdRequest());

      if (!_isAdLoaded) {
        return const AdRewardResult(
          success: false,
          error: 'Ad is not ready yet. Please try again.',
        );
      }
    }

    _isShowingAd = true;

    try {
      Completer<AdRewardResult> completer = Completer<AdRewardResult>();

      await _rewardedAd!.show(
        onUserEarnedReward: (RewardedItem reward, Ad ad) {
          debugPrint('User earned reward: ${reward.amount} ${reward.type}');
        },
        onAdDismissedFullScreenContent: (RewardedAd ad) {
          debugPrint('Ad dismissed');
          ad.dispose();
          _isShowingAd = false;
          _isAdLoaded = false;
          _loadRewardedAd(AdRequest());

          if (!completer.isCompleted) {
            completer.complete(
              const AdRewardResult(
                success: false,
                error: 'Ad was dismissed before completion',
              ),
            );
          }
        },
        onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
          debugPrint('Ad failed to show: $error');
          ad.dispose();
          _isShowingAd = false;
          _isAdLoaded = false;
          _loadRewardedAd(AdRequest());

          if (!completer.isCompleted) {
            completer.complete(
              AdRewardResult(
                success: false,
                error: 'Ad failed to show: ${error.message}',
              ),
            );
          }
        },
        onAdShowedFullScreenContent: (RewardedAd ad) {
          debugPrint('Ad showed fullscreen content');
        },
        onAdImpression: (RewardedAd ad) {
          debugPrint('Ad impression');
        },
      );

      return await completer.future;
    } catch (e) {
      _isShowingAd = false;
      return AdRewardResult(
        success: false,
        error: 'Error showing ad: $e',
      );
    }
  }

  Future<AdRewardResult> processAdReward({
    required String adUnitId,
    required int amount,
    required String rewardType,
  }) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        return const AdRewardResult(
          success: false,
          error: 'User not authenticated',
        );
      }

      final canWatchAd = await _canWatchAd(userId);
      if (!canWatchAd) {
        return const AdRewardResult(
          success: false,
          error: 'Daily ad limit reached',
        );
      }

      final response = await Supabase.instance.client.functions.invoke(
        'verify_ad_reward',
        body: {
          'user_id': userId,
          'ad_unit_id': adUnitId,
          'amount': amount,
          'reward_type': rewardType,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      final result = response.data as Map<String, dynamic>;

      if (result['success'] == true) {
        _lastAdWatchedTime = DateTime.now();

        return AdRewardResult(
          success: true,
          rewardAmount: result['amount'] as int,
        );
      } else {
        return AdRewardResult(
          success: false,
          error: result['error'] as String? ?? 'Server verification failed',
        );
      }
    } catch (e) {
      debugPrint('Error processing ad reward: $e');
      return AdRewardResult(
        success: false,
        error: 'Error processing reward: $e',
      );
    }
  }

  Future<bool> _canWatchAd(String userId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final response = await Supabase.instance.client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .eq('type', 'ad_reward')
          .gte('created_at', startOfDay.toIso8601String());

      final adRewardsToday = (response as List).length;

      return adRewardsToday < AppConstants.maxAdsPerDay;
    } catch (e) {
      debugPrint('Error checking ad eligibility: $e');
      return false;
    }
  }

  bool _isAdInCooldown() {
    if (_lastAdWatchedTime == null) return false;

    final timeSinceLastAd = DateTime.now().difference(_lastAdWatchedTime!);
    return timeSinceLastAd < AppConstants.adCooldown;
  }

  String _getAdUnitId() {
    if (kDebugMode) {
      if (Platform.isIOS) {
        return AppConstants.rewardedAdUnitIdIOS;
      } else {
        return AppConstants.rewardedAdUnitIdAndroid;
      }
    } else {
      return AppConstants.rewardedAdUnitIdAndroid;
    }
  }

  Future<Map<String, dynamic>> getAdStats() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return {};

      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      final startOfMonth = DateTime(today.year, today.month, 1);

      final todayResponse = await Supabase.instance.client
          .from('transactions')
          .select('amount')
          .eq('user_id', userId)
          .eq('type', 'ad_reward')
          .gte('created_at', startOfDay.toIso8601String());

      final weekResponse = await Supabase.instance.client
          .from('transactions')
          .select('amount')
          .eq('user_id', userId)
          .eq('type', 'ad_reward')
          .gte('created_at', startOfWeek.toIso8601String());

      final monthResponse = await Supabase.instance.client
          .from('transactions')
          .select('amount')
          .eq('user_id', userId)
          .eq('type', 'ad_reward')
          .gte('created_at', startOfMonth.toIso8601String());

      final todayAmount = (todayResponse as List)
          .fold(0, (sum, t) => sum + (t['amount'] as int));
      final weekAmount = (weekResponse as List)
          .fold(0, (sum, t) => sum + (t['amount'] as int));
      final monthAmount = (monthResponse as List)
          .fold(0, (sum, t) => sum + (t['amount'] as int));

      return {
        'todayAmount': todayAmount,
        'weekAmount': weekAmount,
        'monthAmount': monthAmount,
        'todayCount': todayResponse.length,
        'canWatch': !_isAdInCooldown() && todayResponse.length < AppConstants.maxAdsPerDay,
        'cooldownRemaining': _isAdInCooldown()
            ? AppConstants.adCooldown - DateTime.now().difference(_lastAdWatchedTime!)
            : Duration.zero,
      };
    } catch (e) {
      debugPrint('Error getting ad stats: $e');
      return {};
    }
  }

  Duration getCooldownRemaining() {
    if (_lastAdWatchedTime == null) return Duration.zero;

    final timeSinceLastAd = DateTime.now().difference(_lastAdWatchedTime!);
    final remainingCooldown = AppConstants.adCooldown - timeSinceLastAd;

    return remainingCooldown.isNegative ? Duration.zero : remainingCooldown;
  }

  bool get isAdLoaded => _isAdLoaded;

  bool get isShowingAd => _isShowingAd;

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isAdLoaded = false;
    _isShowingAd = false;
  }
}