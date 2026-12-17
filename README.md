# Shared Expenses (shared_expenses)

Кросплатформний Flutter-застосунок для обліку витрат групи користувачів
і визначення частки кожного учасника (дисципліна «Кросплатформне
програмування», варіант 25).

## Стан розробки

| ЛР | Зміст |
|----|-------|
| 1 | Створення Flutter-проєкту |
| 2 | Специфікація вимог і прототип інтерфейсу (поза репозиторієм) |
| 3 | Базова структура застосунку та основні екрани без бізнес-логіки |
| 4 | Firebase: Authentication, Analytics, Crashlytics; валідація форм |
| 5 | BLoC, екрани груп і витрат, фільтри, SharedPreferences |

Автентифікація працює через Firebase Authentication (email і пароль):
реєстрація, вхід, відновлення пароля через електронну пошту, відновлення
сеансу, вихід, редагування профілю, зміна фото (готові HTTPS-зображення
або власне посилання) і зміна пароля.

Стан застосунку керується через `flutter_bloc`: `AuthBloc`, `LoginBloc`,
`RegisterBloc`, `ProfileBloc`, `GroupsBloc`, `ExpensesBloc` і `ThemeCubit`.
Групи, учасники, витрати й погашення боргів поки зберігаються в пам'яті
(`MockGroupsRepository` з даними `lib/data/mock_data.dart`), але всі CRUD-
операції, розрахунок часток, балансів і мінімального списку боргів уже
працюють. Тема оформлення та email останнього входу зберігаються на
пристрої через `shared_preferences`.

## Структура `lib/`

```
lib/
├── main.dart            точка входу, Firebase, Crashlytics, SharedPreferences
├── app.dart             RepositoryProvider/BlocProvider, MaterialApp
├── firebase_options.dart конфігурація FlutterFire
├── core/                спільний код
│   ├── constants/       відступи, готові фото профілю
│   ├── routes/          іменовані маршрути з аргументами
│   ├── services/        AnalyticsService
│   ├── theme/           кольори та теми Material 3
│   ├── utils/           форматування сум і дат, валідатори, SnackBar
│   └── widgets/         перевикористовувані віджети
├── data/
│   ├── models/          користувач, учасник, група, витрата, платіж
│   ├── repositories/    автентифікація, профіль, групи, налаштування
│   └── mock_data.dart   тестові дані груп і витрат
├── domain/              розрахунок часток, балансів і боргів
└── features/            екрани та BLoC за функціональними розділами
    ├── auth/            bloc/, screens/
    ├── home/
    ├── groups/          bloc/, screens/, widgets/
    ├── expenses/        bloc/, models/, screens/, widgets/
    ├── profile/         bloc/, screens/, widgets/
    ├── settings/        ThemeCubit, вибір теми
    └── shell/           нижня та бічна навігація
```

## Запуск

```
flutter pub get
flutter run
flutter test
```
