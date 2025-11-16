# BusBoss - Bus Company Management Simulation Game

A cross-platform mobile simulation/management game built entirely with Flutter, where players manage a bus company with multiple offices, fleets, routes, and cargo/passenger logistics while earning and spending BBucks (1 BBuck = 1 INR).

## 🚀 Features

- **Company Management**: Create and manage your bus company empire
- **Multiple Offices**: Establish branches in different cities
- **Fleet Management**: Purchase, maintain, and assign buses to routes
- **Route Creation**: Design routes with distance calculations and schedules
- **Booking System**: Handle passenger and cargo bookings
- **Currency System**: Earn and spend BBucks (1 BBuck = 1 INR)
- **Rewarded Ads**: Watch ads to earn BBucks
- **Media Handling**: Upload images/videos for buses and routes
- **Offline Support**: Cache data for offline gameplay
- **Real-time Updates**: Live synchronization with backend

## 🛠 Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: Riverpod
- **Routing**: Go Router
- **Backend**: Supabase (PostgreSQL + Auth + Storage)
- **Local Cache**: Hive
- **Ads**: Google AdMob (Rewarded Ads)
- **Media**: Cached images, video playback with chewie

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK**: >=3.1.0
- **Dart SDK**: >=3.1.0
- **Node.js**: For Supabase local development (optional)
- **Git**: For version control

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd bus_sim_type1
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Set Up Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Copy your Supabase URL and Anon Key
3. Update the constants in `lib/constants/app_constants.dart`:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 4. Set Up AdMob (Optional)

1. Create an AdMob account at [admob.google.com](https://admob.google.com)
2. Create a new app and get Ad Unit IDs
3. Update the constants in `lib/constants/app_constants.dart`:

```dart
static const String adMobAndroidAppId = 'ca-app-pub-xxxxxxxxxx~xxxxxxxxxx';
static const String adMobIOSAppId = 'ca-app-pub-xxxxxxxxxx~xxxxxxxxxx';
static const String rewardedAdUnitIdAndroid = 'ca-app-pub-xxxxxxxxxx/xxxxxxxxxx';
static const String rewardedAdUnitIdIOS = 'ca-app-pub-xxxxxxxxxx/xxxxxxxxxx';
```

### 5. Run the App

```bash
# Development mode
flutter run

# Release build (Android)
flutter build apk --release

# Release build (iOS)
flutter build ios --release
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Main app widget
├── app_router.dart            # Navigation configuration
├── constants/                # App constants and theme
│   ├── app_constants.dart
│   └── theme.dart
├── models/                   # Data models
│   ├── user.dart
│   ├── company.dart
│   ├── branch.dart
│   ├── bus.dart
│   ├── route_model.dart
│   ├── schedule.dart
│   ├── booking.dart
│   ├── transaction.dart
│   └── media_asset.dart
├── providers/                # Riverpod state management
│   ├── auth_provider.dart
│   ├── office_provider.dart
│   ├── bus_provider.dart
│   ├── route_provider.dart
│   ├── wallet_provider.dart
│   ├── booking_provider.dart
│   └── media_provider.dart
├── services/                 # Business logic and APIs
│   ├── supabase_service.dart
│   ├── media_service.dart
│   ├── ads_service.dart
│   ├── storage_service.dart
│   └── notification_service.dart
├── screens/                  # UI screens
│   ├── auth/
│   ├── dashboard/
│   ├── offices/
│   ├── buses/
│   ├── routes/
│   ├── bookings/
│   ├── wallet/
│   └── settings/
├── widgets/                  # Reusable UI components
│   ├── common/
│   ├── cards/
│   ├── media/
│   └── forms/
└── utils/                    # Helper utilities
    ├── extensions.dart
    ├── validators.dart
    ├── formatters.dart
    └── helpers.dart
```

## 🗄 Database Schema

The app uses Supabase PostgreSQL with the following main tables:

- **users**: User profiles and authentication data
- **companies**: Company information and statistics
- **branches**: Office locations and branch data
- **buses**: Fleet management and bus details
- **routes**: Route information and configurations
- **schedules**: Timetables and schedule management
- **bookings**: Passenger and cargo bookings
- **transactions**: BBucks transactions history
- **media_assets**: Images and videos storage metadata

See `supabase/migrations/` for complete SQL schema and seed data.

## 🔧 Development Setup

### Environment Variables

Create a `.env` file in the root directory:

```bash
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
ADMOB_ANDROID_APP_ID=your_android_app_id
ADMOB_IOS_APP_ID=your_ios_app_id
```

### Running Code Generation

For model serialization and Hive adapters:

```bash
flutter packages pub run build_runner build
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/unit/providers/wallet_provider_test.dart

# Run with coverage
flutter test --coverage
```

### Code Analysis

```bash
# Analyze code
flutter analyze

# Format code
dart format .
```

## 📱 Building for Production

### Android

```bash
# Generate release APK
flutter build apk --release --obfuscate --split-debug-info

# Generate app bundle (for Play Store)
flutter build appbundle --release --obfuscate --split-debug-info
```

### iOS

```bash
# Build for iOS
flutter build ios --release --obfuscate --split-debug-info

# Build with specific configuration
flutter build ios --release --flavor production
```

### Web

```bash
# Build for web
flutter build web --release --web-renderer canvaskit
```

## 🧪 Testing

### Unit Tests

```bash
# Run unit tests
flutter test test/unit/
```

### Widget Tests

```bash
# Run widget tests
flutter test test/widget/
```

### Integration Tests

```bash
# Run integration tests
flutter test test/integration/
```

### Test Coverage

```bash
# Generate coverage report
flutter test --coverage

# Convert coverage to HTML (requires lcov)
genhtml coverage/lcov.info -o coverage/html
```

## 🔌 Environment Configuration

### Development

- Uses test AdMob IDs
- Points to development Supabase project
- Enables debug logging
- Allows hot reload

### Production

- Uses real AdMob IDs
- Points to production Supabase project
- Disables debug logging
- Optimized builds with obfuscation

## 🚨 Troubleshooting

### Common Issues

1. **Build Issues**: Clean and rebuild
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Authentication Problems**: Check Supabase configuration
   - Verify URL and keys
   - Check network connectivity
   - Review RLS policies

3. **Ad Loading Issues**: Test with sample ad unit IDs
   - Use test IDs during development
   - Check AdMob account status
   - Verify network connectivity

4. **Performance Issues**:
   - Enable debug logging
   - Profile with Flutter Inspector
   - Check memory usage with `flutter doctor`

### Debug Mode

Enable debug logging:

```dart
// In main.dart
import 'package:flutter/foundation.dart';
if (kDebugMode) {
  // Debug logging enabled
}
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Code Style

- Follow Dart official style guide
- Use `flutter analyze` for linting
- Format code with `dart format`
- Add tests for new features
- Update documentation

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

- **Documentation**: Check inline code documentation
- **Issues**: Report via GitHub Issues
- **Discussions**: Use GitHub Discussions for questions
- **Email**: [your-email@example.com]

## 🗺 Roadmap

### Phase 1 (Current)
- [x] Basic CRUD operations
- [x] User authentication
- [x] Media upload/display
- [x] Rewarded ads integration
- [x] Offline caching

### Phase 2 (Planned)
- [ ] Real-time bus tracking
- [ ] Advanced cargo logistics
- [ ] Multiplayer company competitions
- [ ] Dynamic pricing algorithms
- [ ] Company stock market

### Phase 3 (Future)
- [ ] AI-powered route optimization
- [ ] Machine learning for demand prediction
- [ ] AR/VR bus preview
- [ ] Blockchain integration for transactions
- [ ] Voice assistant integration

## 🔐 Security Considerations

- All API calls use Supabase RLS policies
- Sensitive data encrypted at rest
- User authentication with JWT tokens
- Rate limiting on ad reward functions
- SQL injection prevention with parameterized queries
- Input validation and sanitization

## 📊 Analytics & Monitoring

- User engagement metrics
- Ad revenue tracking
- Feature usage statistics
- Performance monitoring
- Error tracking and crash reporting

---

Built with ❤️ using Flutter and Supabase