import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'data_failure.dart';
import 'storage_repository.dart';

class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const avatarsBucket = 'avatars';
  static const maxFileSize = 5 * 1024 * 1024;

  final SupabaseClient _client;

  @override
  Future<String> uploadProfilePhoto({
    required String userId,
    required Uint8List bytes,
  }) async {
    if (bytes.length > maxFileSize) {
      throw const DataFailure('Файл завеликий: максимум 5 МБ');
    }
    final format = _ImageFormat.detect(bytes);
    if (format == null) {
      throw const DataFailure('Підтримуються лише зображення JPEG і PNG');
    }

    final path =
        '$userId/${DateTime.now().millisecondsSinceEpoch}.${format.extension}';
    final bucket = _client.storage.from(avatarsBucket);
    try {
      await bucket.uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(
          contentType: format.contentType,
          cacheControl: '31536000',
        ),
      );
    } on StorageException catch (error) {
      throw DataFailure.fromStorage(error);
    }
    return bucket.getPublicUrl(path);
  }
}

enum _ImageFormat {
  jpeg('jpg', 'image/jpeg'),
  png('png', 'image/png');

  const _ImageFormat(this.extension, this.contentType);

  final String extension;
  final String contentType;

  static _ImageFormat? detect(Uint8List bytes) {
    if (bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
      return jpeg;
    }
    if (bytes.length > 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return png;
    }
    return null;
  }
}
