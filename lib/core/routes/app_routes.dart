import 'package:flutter/material.dart';

import '../../features/auth/screens/auth_gate.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_link_sent_screen.dart';
import '../../features/expenses/screens/expense_details_screen.dart';
import '../../features/expenses/screens/expense_form_screen.dart';
import '../../features/groups/screens/group_form_screen.dart';
import '../../features/groups/screens/group_screen.dart';
import '../../features/profile/screens/change_password_screen.dart';
import '../../features/profile/screens/change_photo_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';

abstract final class AppRoutes {
  static const root = '/';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetLinkSent = '/forgot-password/sent';
  static const editProfile = '/profile/edit';
  static const changePassword = '/profile/password';
  static const changePhoto = '/profile/photo';
  static const group = '/group';
  static const newGroup = '/group/new';
  static const editGroup = '/group/edit';
  static const expense = '/expense';
  static const newExpense = '/expense/new';
  static const editExpense = '/expense/edit';

  static const _formRoutes = {newGroup, editGroup, newExpense, editExpense};

  static Route<void>? onGenerateRoute(RouteSettings settings) {
    final argument = settings.arguments;
    final Widget? page = switch (settings.name) {
      root => const AuthGate(),
      register => const RegisterScreen(),
      forgotPassword => const ForgotPasswordScreen(),
      resetLinkSent => const ResetLinkSentScreen(),
      editProfile => const EditProfileScreen(),
      changePassword => const ChangePasswordScreen(),
      changePhoto => const ChangePhotoScreen(),
      group => GroupScreen(groupId: argument! as String),
      newGroup => const GroupFormScreen(),
      editGroup => GroupFormScreen(groupId: argument! as String),
      expense => ExpenseDetailsScreen(expenseId: argument! as String),
      newExpense => ExpenseFormScreen(groupId: argument! as String),
      editExpense => ExpenseFormScreen(expenseId: argument! as String),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<void>(
      settings: settings,
      fullscreenDialog: _formRoutes.contains(settings.name),
      builder: (_) => page,
    );
  }
}
