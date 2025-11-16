import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'constants/app_constants.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initializeHive();
  await _initializeSupabase();

  runApp(
    const ProviderScope(
      child: BusBossApp(),
    ),
  );
}

Future<void> _initializeHive() async {
  final appDocumentDirectory = await getApplicationDocumentsDirectory();

  await Hive.initFlutter(appDocumentDirectory.path);

  await Hive.openBox('user_cache');
  await Hive.openBox('media_cache');
  await Hive.openBox('settings');
  await Hive.openBox('offline_data');
}

Future<void> _initializeSupabase() async {
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
    authOptions: const AuthOptions(
      persistSession: true,
      autoRefreshRefreshToken: true,
    ),
    realtimeClientOptions: const RealtimeClientOptions(
      events: ['*'],
    ),
  );
}