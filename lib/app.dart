import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/routes/app_routes.dart';
import 'core/services/analytics_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/groups_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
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
    required this.settingsRepository,
    required this.analytics,
  });

  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final GroupsRepository groupsRepository;
  final SettingsRepository settingsRepository;
  final AnalyticsService analytics;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: profileRepository),
        RepositoryProvider.value(value: groupsRepository),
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
      title: 'Shared Expenses',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      navigatorObservers: [context.read<AnalyticsService>().observer],
      initialRoute: AppRoutes.root,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
