import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/analytics_service.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/mock_groups_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final preferences = await SharedPreferences.getInstance();
  final authRepository = FirebaseAuthRepository();

  runApp(
    SharedExpensesApp(
      authRepository: authRepository,
      profileRepository: ProfileRepository(),
      groupsRepository: MockGroupsRepository(authRepository: authRepository),
      settingsRepository: SettingsRepository(preferences),
      analytics: AnalyticsService(),
    ),
  );
}
