class AppConstants {
  AppConstants._();

  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  static const String adMobAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String adMobIOSAppId = 'ca-app-pub-3940256099942544~1458002511';
  static const String rewardedAdUnitIdAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String rewardedAdUnitIdIOS = 'ca-app-pub-3940256099942544/1712485313';

  static const String appName = 'BusBoss';
  static const String appVersion = '1.0.0';

  static const int maxAdsPerDay = 10;
  static const Duration adCooldown = Duration(minutes: 5);
  static const int minRewardBBucks = 10;
  static const int maxRewardBBucks = 50;

  static const int maxFileSizeMB = 10;
  static const int thumbnailSize = 300;
  static const int videoPreviewDurationSeconds = 10;

  static const Duration networkTimeout = Duration(seconds: 30);
  static const Duration cacheExpiry = Duration(hours: 24);

  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> supportedVideoFormats = ['mp4', 'mov', 'avi'];

  static const String busImagesBucket = 'bus-images';
  static const String routeImagesBucket = 'route-images';
  static const String userAvatarsBucket = 'user-avatars';
  static const String videoPreviewsBucket = 'video-previews';

  static const Map<String, int> adRewardMapping = {
    'short': 10,
    'medium': 25,
    'long': 50,
  };
}