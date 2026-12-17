import 'dart:typed_data';

abstract interface class StorageRepository {
  Future<String> uploadProfilePhoto({
    required String userId,
    required Uint8List bytes,
  });
}
