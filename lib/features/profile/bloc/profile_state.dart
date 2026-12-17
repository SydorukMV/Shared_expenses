part of 'profile_bloc.dart';

enum ProfileStatus {
  idle,
  inProgress,
  success,
  failure,
  reauthenticationRequired,
}

enum ProfileOperation { none, details, photo, password }

final class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.status = ProfileStatus.idle,
    this.operation = ProfileOperation.none,
    this.message,
    this.pendingEmail,
  });

  final AppUser? user;
  final ProfileStatus status;
  final ProfileOperation operation;
  final String? message;
  final String? pendingEmail;

  bool isInProgress(ProfileOperation operation) =>
      status == ProfileStatus.inProgress && this.operation == operation;

  bool isSuccessOf(ProfileOperation operation) =>
      status == ProfileStatus.success && this.operation == operation;

  ProfileState withUser(AppUser? user) => ProfileState(
    user: user,
    status: status,
    operation: operation,
    message: message,
    pendingEmail: pendingEmail,
  );

  ProfileState inProgress(ProfileOperation operation) => ProfileState(
    user: user,
    status: ProfileStatus.inProgress,
    operation: operation,
  );

  ProfileState succeeded(String message) => ProfileState(
    user: user,
    status: ProfileStatus.success,
    operation: operation,
    message: message,
  );

  ProfileState failed(String message) => ProfileState(
    user: user,
    status: ProfileStatus.failure,
    operation: operation,
    message: message,
  );

  ProfileState reauthenticationRequired(String email) => ProfileState(
    user: user,
    status: ProfileStatus.reauthenticationRequired,
    operation: operation,
    pendingEmail: email,
  );

  @override
  List<Object?> get props => [user, status, operation, message, pendingEmail];
}
