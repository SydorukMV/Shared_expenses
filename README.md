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
| 6 | Cloud Firestore, правила доступу, BLoC форм, Supabase Storage для фото |

Автентифікація працює через Firebase Authentication (email і пароль):
реєстрація, вхід, відновлення пароля через електронну пошту, відновлення
сеансу, вихід, редагування профілю, зміна фото (готові HTTPS-зображення
або власне посилання) і зміна пароля.

Стан застосунку керується через `flutter_bloc`: `AuthBloc`, `LoginBloc`,
`RegisterBloc`, `ProfileBloc`, `GroupsBloc`, `ExpensesBloc`,
`GroupFormBloc`, `ExpenseFormBloc` і `ThemeCubit`.

Групи, учасники, витрати й погашення боргів зберігаються в Cloud Firestore:

```
users/{uid}                          профіль: ім'я, email, фото
groups/{groupId}                     назва, категорія, власник, memberIds, members
groups/{groupId}/expenses/{id}       витрати групи
groups/{groupId}/settlements/{id}    погашені борги
```

Правила доступу описані у `firestore.rules`: групу та її витрати бачать і
змінюють лише учасники, видаляє групу лише власник. Розгортання правил:

```
firebase deploy --only firestore
```

Фото профілю завантажуються в публічний bucket `avatars` Supabase Storage
(JPEG або PNG до 5 МБ, кожен користувач у власній папці). Тема оформлення та
email останнього входу зберігаються на пристрої через `shared_preferences`.

Для локальної перевірки можна запустити емулятори Firebase і зібрати
застосунок з параметром `FIREBASE_EMULATOR_HOST`:

```
firebase emulators:start --only auth,firestore
flutter run -d chrome --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1
```

## Структура `lib/`

```
lib/
├── main.dart            точка входу, Firebase, Crashlytics, SharedPreferences
├── app.dart             RepositoryProvider/BlocProvider, MaterialApp
├── firebase_options.dart конфігурація FlutterFire
├── core/                спільний код
│   ├── config/          параметри Supabase
│   ├── constants/       відступи, готові фото профілю
│   ├── routes/          іменовані маршрути з аргументами
│   ├── services/        AnalyticsService
│   ├── theme/           кольори та теми Material 3
│   ├── utils/           форматування сум і дат, валідатори, SnackBar
│   └── widgets/         перевикористовувані віджети
├── data/
│   ├── models/          користувач, учасник, група, витрата, платіж
│   ├── repositories/    Firebase Auth, Firestore, Supabase Storage, налаштування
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
