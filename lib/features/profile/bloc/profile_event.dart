part of 'profile_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileSubscriptionRequested extends ProfileEvent {
  const ProfileSubscriptionRequested();
}

final class ProfileDetailsSubmitted extends ProfileEvent {
  const ProfileDetailsSubmitted({required this.fullName, required this.email});

  final String fullName;
  final String email;
}

final class ProfileReauthenticationSubmitted extends ProfileEvent {
  const ProfileReauthenticationSubmitted(this.password);

  final String? password;
}

final class ProfilePhotoSubmitted extends ProfileEvent {
  const ProfilePhotoSubmitted(this.photoUrl, {required this.source});

  final String? photoUrl;
  final String source;
}

final class ProfilePhotoUploadRequested extends ProfileEvent {
  const ProfilePhotoUploadRequested(this.bytes, {required this.source});

  final Uint8List bytes;
  final String source;
}

final class ProfilePasswordSubmitted extends ProfileEvent {
  const ProfilePasswordSubmitted({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}
