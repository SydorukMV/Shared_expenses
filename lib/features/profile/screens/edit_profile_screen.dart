import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/app_user.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/current_user_builder.dart';
import '../widgets/password_confirm_dialog.dart';
import '../widgets/photo_options_sheet.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AppUser _initialUser = context.read<ProfileBloc>().state.user!;
  late final _nameController = TextEditingController(
    text: _initialUser.fullName,
  );
  late final _emailController = TextEditingController(text: _initialUser.email);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(
      ProfileDetailsSubmitted(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
      ),
    );
  }

  Future<void> _onStateChanged(BuildContext context, ProfileState state) async {
    final bloc = context.read<ProfileBloc>();
    if (state.status == ProfileStatus.reauthenticationRequired) {
      final password = await showPasswordConfirmDialog(context);
      bloc.add(ProfileReauthenticationSubmitted(password));
    } else if (state.isSuccessOf(ProfileOperation.details)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      child: Scaffold(
        appBar: AppBar(title: const Text('Редагування профілю')),
        body: Form(
          key: _formKey,
          child: FormPageBody(
            children: [
              CurrentUserBuilder(
                builder: (context, user) => Column(
                  children: [
                    UserAvatar(
                      initials: user.initials,
                      photoUrl: user.photoUrl,
                      radius: 48,
                      showCameraBadge: true,
                      onTap: () => showPhotoOptionsSheet(context, user),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => showPhotoOptionsSheet(context, user),
                      child: const Text('Змінити фото'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _nameController,
                label: 'Ім\'я та прізвище',
                keyboardType: TextInputType.name,
                validator: Validators.fullName,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                helperText: 'Після зміни email на нову адресу буде надіслано лист для підтвердження',
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.xl),
              BlocSelector<ProfileBloc, ProfileState, bool>(
                selector: (state) =>
                    state.isInProgress(ProfileOperation.details),
                builder: (context, isLoading) => PrimaryButton(
                  label: 'Зберегти зміни',
                  isLoading: isLoading,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
