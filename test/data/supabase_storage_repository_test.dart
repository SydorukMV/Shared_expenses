import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_expenses/data/repositories/data_failure.dart';
import 'package:shared_expenses/data/repositories/supabase_storage_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  const url = 'https://project.supabase.co';
  final png = Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0,
    1,
  ]);
  final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 1]);

  late List<http.Request> requests;

  String? partContentType(http.Request request) {
    final body = latin1.decode(request.bodyBytes);
    return RegExp(
      r'content-type: ([\w/]+)',
      caseSensitive: false,
    ).firstMatch(body)?.group(1);
  }

  SupabaseStorageRepository repository({int status = 200}) {
    requests = [];
    final client = SupabaseClient(
      url,
      'test-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        if (status != 200) {
          return http.Response(
            jsonEncode({
              'statusCode': '$status',
              'error': 'Error',
              'message': 'denied',
            }),
            status,
          );
        }
        return http.Response(jsonEncode({'Key': 'avatars/u1/1.png'}), 200);
      }),
    );
    return SupabaseStorageRepository(client: client);
  }

  test(
    'завантажує PNG у папку користувача та повертає публічне посилання',
    () async {
      final storage = repository();

      final publicUrl = await storage.uploadProfilePhoto(
        userId: 'u1',
        bytes: png,
      );

      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url.path,
        matches(RegExp(r'/storage/v1/object/avatars/u1/\d+\.png$')),
      );
      expect(partContentType(request), 'image/png');
      expect(
        publicUrl,
        startsWith('$url/storage/v1/object/public/avatars/u1/'),
      );
    },
  );

  test('визначає JPEG за сигнатурою файлу', () async {
    final storage = repository();

    final publicUrl = await storage.uploadProfilePhoto(
      userId: 'u1',
      bytes: jpeg,
    );

    expect(partContentType(requests.single), 'image/jpeg');
    expect(publicUrl, endsWith('.jpg'));
  });

  test('не надсилає на сервер файли інших форматів', () async {
    final storage = repository();

    expect(
      () => storage.uploadProfilePhoto(
        userId: 'u1',
        bytes: Uint8List.fromList(utf8.encode('plain text file')),
      ),
      throwsA(isA<DataFailure>()),
    );
    expect(requests, isEmpty);
  });

  test('не надсилає файли більші за 5 МБ', () async {
    final storage = repository();
    final big = Uint8List(SupabaseStorageRepository.maxFileSize + 1)
      ..setAll(0, png);

    await expectLater(
      storage.uploadProfilePhoto(userId: 'u1', bytes: big),
      throwsA(isA<DataFailure>()),
    );
    expect(requests, isEmpty);
  });

  test('перетворює відмову сховища на зрозуміле повідомлення', () async {
    final storage = repository(status: 403);

    await expectLater(
      storage.uploadProfilePhoto(userId: 'u1', bytes: png),
      throwsA(
        isA<DataFailure>().having(
          (f) => f.message,
          'message',
          contains('доступ'),
        ),
      ),
    );
  });
}
