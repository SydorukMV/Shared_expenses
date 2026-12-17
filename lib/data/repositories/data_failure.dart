import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DataFailure implements Exception {
  const DataFailure(this.message, {this.code});

  factory DataFailure.fromFirebase(FirebaseException error) {
    return DataFailure(
      _firestoreMessages[error.code] ?? _defaultMessage,
      code: error.code,
    );
  }

  factory DataFailure.fromStorage(StorageException error) {
    return DataFailure(
      _storageMessages[error.statusCode] ?? _defaultMessage,
      code: error.statusCode,
    );
  }

  final String message;
  final String? code;

  static const _defaultMessage =
      'Не вдалося зберегти дані. Спробуйте ще раз пізніше';

  static const _firestoreMessages = {
    'permission-denied': 'Недостатньо прав для цієї дії',
    'unauthenticated': 'Сеанс завершено. Увійдіть повторно',
    'not-found': 'Запис уже видалено',
    'unavailable': 'Немає з\'єднання з сервером. Спробуйте пізніше',
    'deadline-exceeded': 'Сервер не відповідає. Спробуйте пізніше',
    'resource-exhausted': 'Перевищено ліміт запитів. Спробуйте пізніше',
  };

  static const _storageMessages = {
    '400': 'Файл пошкоджений або має неправильний формат',
    '403': 'Немає доступу до файлового сховища',
    '413': 'Файл завеликий: максимум 5 МБ',
    '415': 'Підтримуються лише зображення JPEG і PNG',
  };

  @override
  String toString() => message;
}
