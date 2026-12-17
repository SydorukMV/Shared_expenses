import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/services/analytics_service.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/firestore_groups_repository.dart';
import 'data/repositories/firestore_users_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/supabase_storage_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
  if (emulatorHost.isNotEmpty) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  }

  if (!kIsWeb) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final preferences = await SharedPreferences.getInstance();

  runApp(
    SharedExpensesApp(
      authRepository: FirebaseAuthRepository(),
      profileRepository: ProfileRepository(),
      groupsRepository: FirestoreGroupsRepository(),
      usersRepository: FirestoreUsersRepository(),
      storageRepository: SupabaseStorageRepository(),
      settingsRepository: SettingsRepository(preferences),
      analytics: AnalyticsService(),
    ),
  );
}
