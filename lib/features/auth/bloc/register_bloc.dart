import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/analytics_service.dart';
import '../../../data/repositories/auth_failure.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/settings_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({
    required AuthRepository authRepository,
    required SettingsRepository settingsRepository,
    required AnalyticsService analytics,
  }) : _authRepository = authRepository,
       _settingsRepository = settingsRepository,
       _analytics = analytics,
       super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AuthRepository _authRepository;
  final SettingsRepository _settingsRepository;
  final AnalyticsService _analytics;

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterLoading());
    try {
      await _authRepository.signUp(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
      );
      await _settingsRepository.saveLastEmail(event.email);
      _analytics.logSignUp();
      emit(const RegisterSuccess());
    } on AuthFailure catch (failure) {
      emit(RegisterFailure('Не вдалося зареєструватися. ${failure.message}'));
    }
  }
}
