import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_expenses/core/utils/input_formatters.dart';
import 'package:shared_expenses/core/utils/validators.dart';
import 'package:shared_expenses/core/widgets/app_text_field.dart';

void main() {
  late TextEditingController email;
  late TextEditingController password;
  late GlobalKey<FormState> formKey;

  setUp(() {
    email = TextEditingController();
    password = TextEditingController();
    formKey = GlobalKey<FormState>();
  });

  tearDown(() {
    email.dispose();
    password.dispose();
  });

  Future<void> pumpForm(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: email,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  controller: password,
                  label: 'Пароль',
                  isPassword: true,
                  validator: Validators.password,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('помилка не з\'являється під час введення', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Email'), 'o');
    await tester.pump();
    expect(find.text('Некоректний формат email'), findsNothing);

    await tester.enterText(field('Пароль'), 'a');
    await tester.pump();
    expect(find.text('Щонайменше 8 символів, літери та цифри'), findsNothing);
  });

  testWidgets('помилка з\'являється після виходу з поля і зникає після '
      'виправлення', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Email'), 'olena@');
    await tester.pump();
    await tester.tap(field('Пароль'));
    await tester.pump();
    expect(find.text('Некоректний формат email'), findsOneWidget);

    await tester.enterText(field('Email'), 'olena@example.com');
    await tester.pump();
    expect(find.text('Некоректний формат email'), findsNothing);
  });

  testWidgets('після натискання кнопки помилки оновлюються під час '
      'виправлення', (tester) async {
    await pumpForm(tester);

    formKey.currentState!.validate();
    await tester.pump();
    expect(find.text('Введіть email'), findsOneWidget);

    await tester.enterText(field('Email'), 'o');
    await tester.pump();
    expect(find.text('Некоректний формат email'), findsOneWidget);

    await tester.enterText(field('Email'), 'olena@example.com');
    await tester.pump();
    expect(find.text('Некоректний формат email'), findsNothing);
  });

  testWidgets('email і пароль передаються клавіатурі без автокорекції', (
    tester,
  ) async {
    await pumpForm(tester);

    final emailField = tester.widget<TextField>(field('Email'));
    final passwordField = tester.widget<TextField>(field('Пароль'));

    expect(emailField.autocorrect, isFalse);
    expect(emailField.keyboardType, TextInputType.emailAddress);
    expect(passwordField.autocorrect, isFalse);
    expect(passwordField.enableSuggestions, isFalse);
  });

  testWidgets('у поле email не потрапляє пробіл після крапки', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Email'), 'olena. koval@example. com');
    await tester.pump();

    expect(email.text, 'olena.koval@example.com');
  });

  test('у полі «Email або ім\'я» пробіли прибираються лише з email', () {
    TextEditingValue format(String text) => InputFormatters.emailOrName
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

    expect(format('Олена Коваль').text, 'Олена Коваль');
    expect(format('olena. koval@example. com').text, 'olena.koval@example.com');
  });
}
