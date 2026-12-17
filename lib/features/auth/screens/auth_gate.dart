import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/widgets.dart';
import '../../shell/main_shell.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/login_bloc.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(
        authRepository: context.read(),
        settingsRepository: context.read(),
        analytics: context.read(),
      ),
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              final isSignedIn = state.status == AuthStatus.authenticated;
              context.read<AnalyticsService>().logScreen(
                isSignedIn ? 'home' : 'login',
              );
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.status == AuthStatus.unknown &&
                current.status == AuthStatus.authenticated,
            listener: (context, state) => showAppSnackBar(
              context,
              'Сеанс відновлено. Ви увійшли як ${state.user!.email}',
            ),
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.status == AuthStatus.authenticated &&
                current.status == AuthStatus.unauthenticated,
            listener: (context, state) =>
                showAppSnackBar(context, 'Ви вийшли з облікового запису'),
          ),
          BlocListener<LoginBloc, LoginState>(
            listener: (context, state) {
              switch (state) {
                case LoginSuccess(:final email):
                  showAppSnackBar(context, 'Вхід виконано: $email');
                case LoginFailure(:final message):
                  showAppSnackBar(context, message, isError: true);
                case LoginInitial() || LoginLoading():
                  break;
              }
            },
          ),
        ],
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) => switch (state.status) {
            AuthStatus.unknown => const _SessionRestoreView(),
            AuthStatus.unauthenticated => const LoginScreen(),
            AuthStatus.authenticated => MainShell(
              key: ValueKey(state.user!.uid),
              userId: state.user!.uid,
            ),
          },
        ),
      ),
    );
  }
}

class _SessionRestoreView extends StatelessWidget {
  const _SessionRestoreView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(),
            const SizedBox(height: AppSpacing.lg),
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Відновлення сеансу…',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
