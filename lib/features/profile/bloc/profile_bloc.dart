import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/analytics_service.dart';
import '../../../data/models/app_user.dart';
import '../../../data/repositories/auth_failure.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/data_failure.dart';
import '../../../data/repositories/groups_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/repositories/storage_repository.dart';
import '../../../data/repositories/users_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
    required UsersRepository usersRepository,
    required GroupsRepository groupsRepository,
    required StorageRepository storageRepository,
    required AnalyticsService analytics,
  }) : _authRepository = authRepository,
       _profileRepository = profileRepository,
       _usersRepository = usersRepository,
       _groupsRepository = groupsRepository,
       _storageRepository = storageRepository,
       _analytics = analytics,
       super(ProfileState(user: authRepository.currentUser)) {
    on<ProfileSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<ProfileDetailsSubmitted>(_onDetailsSubmitted, transformer: droppable());
    on<ProfileReauthenticationSubmitted>(
      _onReauthenticationSubmitted,
      transformer: droppable(),
    );
    on<ProfilePhotoSubmitted>(_onPhotoSubmitted, transformer: droppable());
    on<ProfilePhotoUploadRequested>(
      _onPhotoUploadRequested,
      transformer: droppable(),
    );
    on<ProfilePasswordSubmitted>(
      _onPasswordSubmitted,
      transformer: droppable(),
    );
  }

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final UsersRepository _usersRepository;
  final GroupsRepository _groupsRepository;
  final StorageRepository _storageRepository;
  final AnalyticsService _analytics;
  AppUser? _syncedUser;

  Future<void> _onSubscriptionRequested(
    ProfileSubscriptionRequested event,
    Emitter<ProfileState> emit,
  ) {
    return emit.forEach(
      _authRepository.userChanges(),
      onData: (user) {
        if (user != null && user != _syncedUser) {
          _syncedUser = user;
          unawaited(_syncProfile(user));
        }
        return state.withUser(user);
      },
    );
  }

  Future<void> _syncProfile(AppUser user) async {
    try {
      await _usersRepository.saveProfile(user);
      await _groupsRepository.updateMemberProfile(user);
    } on DataFailure {
      _syncedUser = null;
    }
  }

  Future<void> _onDetailsSubmitted(
    ProfileDetailsSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;
    emit(state.inProgress(ProfileOperation.details));
    try {
      if (event.fullName != user.fullName) {
        await _profileRepository.updateFullName(event.fullName);
      }
      if (event.email == user.email) {
        _analytics.logProfileUpdated(emailChanged: false);
        emit(state.succeeded('Зміни збережено'));
        return;
      }
      await _changeEmail(event.email, emit);
    } on AuthFailure catch (failure) {
      emit(
        failure.requiresRecentLogin
            ? state.reauthenticationRequired(event.email)
            : state.failed(failure.message),
      );
    }
  }

  Future<void> _onReauthenticationSubmitted(
    ProfileReauthenticationSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final email = state.pendingEmail;
    final password = event.password;
    if (email == null) return;
    if (password == null) {
      emit(state.failed('Email не змінено: потрібно підтвердити пароль'));
      return;
    }
    emit(state.inProgress(ProfileOperation.details));
    try {
      await _profileRepository.reauthenticate(password);
      await _changeEmail(email, emit);
    } on AuthFailure catch (failure) {
      emit(state.failed(failure.message));
    }
  }

  Future<void> _changeEmail(String email, Emitter<ProfileState> emit) async {
    await _profileRepository.updateEmail(email);
    _analytics.logProfileUpdated(emailChanged: true);
    emit(
      state.succeeded(
        'Зміни збережено. Підтвердьте новий email за посиланням у листі на $email',
      ),
    );
  }

  Future<void> _onPhotoSubmitted(
    ProfilePhotoSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.inProgress(ProfileOperation.photo));
    try {
      await _profileRepository.updatePhotoUrl(event.photoUrl);
      _analytics.logProfilePhotoChanged(event.source);
      emit(
        state.succeeded(
          event.photoUrl == null
              ? 'Фото профілю видалено'
              : 'Фото профілю оновлено',
        ),
      );
    } on AuthFailure catch (failure) {
      emit(state.failed(failure.message));
    }
  }

  Future<void> _onPhotoUploadRequested(
    ProfilePhotoUploadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;
    emit(state.inProgress(ProfileOperation.photo));
    try {
      final photoUrl = await _storageRepository.uploadProfilePhoto(
        userId: user.uid,
        bytes: event.bytes,
      );
      await _profileRepository.updatePhotoUrl(photoUrl);
      _analytics.logProfilePhotoChanged(event.source);
      emit(state.succeeded('Фото профілю оновлено'));
    } on DataFailure catch (failure) {
      emit(state.failed(failure.message));
    } on AuthFailure catch (failure) {
      emit(state.failed(failure.message));
    }
  }

  Future<void> _onPasswordSubmitted(
    ProfilePasswordSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.inProgress(ProfileOperation.password));
    try {
      await _profileRepository.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      _analytics.logPasswordChanged();
      emit(state.succeeded('Пароль змінено'));
    } on AuthFailure catch (failure) {
      emit(
        state.failed(
          failure.requiresRecentLogin
              ? 'Сеанс застарів. Вийдіть і увійдіть повторно, щоб змінити пароль'
              : 'Не вдалося змінити пароль. ${failure.message}',
        ),
      );
    }
  }
}
