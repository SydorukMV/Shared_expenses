import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import 'theme_cubit.dart';

Future<void> showThemeModeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, currentMode) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'Тема оформлення',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final mode in ThemeMode.values)
              ListTile(
                leading: Icon(mode.icon),
                title: Text(mode.label),
                trailing: mode == currentMode ? const Icon(Icons.check) : null,
                selected: mode == currentMode,
                onTap: () {
                  context.read<ThemeCubit>().changeThemeMode(mode);
                  Navigator.of(sheetContext).pop();
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    ),
  );
}
