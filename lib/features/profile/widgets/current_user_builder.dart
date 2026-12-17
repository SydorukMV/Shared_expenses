import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/app_user.dart';
import '../bloc/profile_bloc.dart';

class CurrentUserBuilder extends StatelessWidget {
  const CurrentUserBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, AppUser user) builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProfileBloc, ProfileState, AppUser?>(
      selector: (state) => state.user,
      builder: (context, user) =>
          user == null ? const SizedBox.shrink() : builder(context, user),
    );
  }
}
