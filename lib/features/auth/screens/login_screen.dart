import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/settings_repository.dart';
import '../bloc/login_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: context.read<SettingsRepository>().lastEmail,
  );
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
      LoginSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigator = Navigator.of(context);

    return Scaffold(
      body: Form(
        key: _formKey,
        child: FormPageBody(
          centerVertically: true,
          children: [
            const Align(alignment: Alignment.centerLeft, child: AppLogo()),
            const SizedBox(height: AppSpacing.lg),
            Text('Вхід', style: theme.textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Shared Expenses — облік витрат групи та частки кожного учасника',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _emailController,
              label: 'Email',
              prefixIcon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _passwordController,
              label: 'Пароль',
              prefixIcon: Icons.lock,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: Validators.notEmpty('Введіть пароль'),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => navigator.pushNamed(AppRoutes.forgotPassword),
                child: const Text('Забули пароль?'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            BlocSelector<LoginBloc, LoginState, bool>(
              selector: (state) => state is LoginLoading,
              builder: (context, isLoading) => PrimaryButton(
                label: 'Увійти',
                isLoading: isLoading,
                onPressed: _signIn,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Немає облікового запису?'),
                TextButton(
                  onPressed: () => navigator.pushNamed(AppRoutes.register),
                  child: const Text('Зареєструватися'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
