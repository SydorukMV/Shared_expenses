import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/routes/app_routes.dart';
import 'core/services/analytics_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/groups_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/storage_repository.dart';
import 'data/repositories/users_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/expenses/bloc/expenses_bloc.dart';
import 'features/groups/bloc/groups_bloc.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/settings/theme_cubit.dart';

class SharedExpensesApp extends StatelessWidget {
  const SharedExpensesApp({
    super.key,
    required this.authRepository,
    required this.profileRepository,
    required this.groupsRepository,
    required this.usersRepository,
    required this.storageRepository,
    required this.settingsRepository,
    required this.analytics,
  });

  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final GroupsRepository groupsRepository;
  final UsersRepository usersRepository;
  final StorageRepository storageRepository;
  final SettingsRepository settingsRepository;
  final AnalyticsService analytics;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: profileRepository),
        RepositoryProvider.value(value: groupsRepository),
        RepositoryProvider.value(value: usersRepository),
        RepositoryProvider.value(value: storageRepository),
        RepositoryProvider.value(value: settingsRepository),
        RepositoryProvider.value(value: analytics),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(settingsRepository)),
          BlocProvider(
            create: (_) =>
                AuthBloc(authRepository: authRepository)
                  ..add(const AuthSubscriptionRequested()),
          ),
          BlocProvider(
            create: (_) => ProfileBloc(
              authRepository: authRepository,
              profileRepository: profileRepository,
              usersRepository: usersRepository,
              groupsRepository: groupsRepository,
              storageRepository: storageRepository,
              analytics: analytics,
            )..add(const ProfileSubscriptionRequested()),
          ),
          BlocProvider(
            create: (_) => GroupsBloc(groupsRepository: groupsRepository),
          ),
          BlocProvider(
            create: (_) => ExpensesBloc(groupsRepository: groupsRepository),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (!AppConfig.isDev) return content;
        return Banner(
          message: 'DEV',
          location: BannerLocation.topEnd,
          color: Colors.deepOrange,
          child: content,
        );
      },
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      navigatorObservers: [context.read<AnalyticsService>().observer],
      initialRoute: AppRoutes.root,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
