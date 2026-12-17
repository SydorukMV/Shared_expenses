import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/analytics_service.dart';
import '../../../data/repositories/auth_failure.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/settings_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required AuthRepository authRepository,
    required SettingsRepository settingsRepository,
    required AnalyticsService analytics,
  }) : _authRepository = authRepository,
       _settingsRepository = settingsRepository,
       _analytics = analytics,
       super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AuthRepository _authRepository;
  final SettingsRepository _settingsRepository;
  final AnalyticsService _analytics;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    try {
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      await _settingsRepository.saveLastEmail(event.email);
      _analytics.logLogin();
      emit(LoginSuccess(event.email));
    } on AuthFailure catch (failure) {
      emit(LoginFailure('Не вдалося увійти. ${failure.message}'));
    }
  }
}
