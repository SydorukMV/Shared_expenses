import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbars.dart';
import '../../../data/models/app_user.dart';
import '../bloc/profile_bloc.dart';

Future<void> showPhotoOptionsSheet(BuildContext context, AppUser user) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      final photoUrl = user.photoUrl;

      void closeAnd(VoidCallback action) {
        Navigator.of(sheetContext).pop();
        action();
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text('Фото профілю', style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Вибрати з галереї'),
              onTap: () => closeAnd(
                () => _pickAndUpload(context, ImageSource.gallery),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Зробити фото'),
              onTap: () =>
                  closeAnd(() => _pickAndUpload(context, ImageSource.camera)),
            ),
            ListTile(
              leading: const Icon(Icons.face),
              title: const Text('Готові зображення або посилання'),
              onTap: () => closeAnd(
                () => Navigator.of(context).pushNamed(AppRoutes.changePhoto),
              ),
            ),
            if (photoUrl != null) ...[
              ListTile(
                leading: const Icon(Icons.visibility),
                title: const Text('Переглянути фото'),
                onTap: () => closeAnd(() => _showPhoto(context, photoUrl)),
              ),
              ListTile(
                leading: Icon(Icons.delete, color: colors.error),
                title: Text(
                  'Видалити фото',
                  style: TextStyle(color: colors.error),
                ),
                onTap: () => closeAnd(() => _removePhoto(context)),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Text(
                'JPEG або PNG до 5 МБ. Фото буде стиснуто до 512×512 пікселів',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _pickAndUpload(BuildContext context, ImageSource source) async {
  final profileBloc = context.read<ProfileBloc>();
  final XFile? image;
  try {
    image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
      requestFullMetadata: false,
    );
  } on Exception {
    if (context.mounted) {
      showAppSnackBar(
        context,
        source == ImageSource.camera
            ? 'Немає доступу до камери'
            : 'Немає доступу до галереї',
        isError: true,
      );
    }
    return;
  }
  if (image == null) return;
  final bytes = await image.readAsBytes();
  profileBloc.add(
    ProfilePhotoUploadRequested(
      bytes,
      source: source == ImageSource.camera ? 'camera' : 'gallery',
    ),
  );
}

void _showPhoto(BuildContext context, String url) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text('Не вдалося завантажити фото'),
        ),
      ),
    ),
  );
}

void _removePhoto(BuildContext context) {
  context.read<ProfileBloc>().add(
    const ProfilePhotoSubmitted(null, source: 'removed'),
  );
}
