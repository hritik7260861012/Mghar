import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../constants/storage_paths.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';

/// Client-side media validation. Storage bucket rules independently enforce
/// size and content type; this layer just gives fast, localized feedback.
class MediaValidator {
  const MediaValidator._();

  static const Set<String> allowedImageTypes = <String>{
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  static const Set<String> allowedDocumentTypes = <String>{
    'application/pdf',
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  static AppException? validateImage({
    required int byteLength,
    required String mimeType,
  }) {
    if (!allowedImageTypes.contains(mimeType.toLowerCase())) {
      return const AppException(AppErrorCode.storageInvalidType);
    }
    if (byteLength <= 0) {
      return const AppException(AppErrorCode.storageUploadFailed);
    }
    if (byteLength > AppConfig.maxImageBytes) {
      return const AppException(AppErrorCode.storageTooLarge);
    }
    return null;
  }

  static AppException? validateDocument({
    required int byteLength,
    required String mimeType,
  }) {
    if (!allowedDocumentTypes.contains(mimeType.toLowerCase())) {
      return const AppException(AppErrorCode.storageInvalidType);
    }
    if (byteLength <= 0) {
      return const AppException(AppErrorCode.storageUploadFailed);
    }
    if (byteLength > AppConfig.maxVerificationDocBytes) {
      return const AppException(AppErrorCode.storageTooLarge);
    }
    return null;
  }
}

abstract interface class MediaStorageService {
  Future<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  });
  Future<String> uploadVerificationDocument({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  });
  Future<String> uploadPropertyImage({
    required String propertyId,
    required Uint8List bytes,
    required String mimeType,
  });
  Future<String> getDownloadUrl(String path);
  Future<void> deleteAtPath(String path);
}

class SupabaseMediaStorageService implements MediaStorageService {
  SupabaseMediaStorageService(this._client);

  final SupabaseClient _client;

  @override
  Future<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final validation = MediaValidator.validateImage(
      byteLength: bytes.length,
      mimeType: mimeType,
    );
    if (validation != null) throw validation;
    try {
      final path = StoragePaths.profileImage(uid, _fileNameFor(mimeType));
      final bucket = _client.storage.from(StoragePaths.profileImagesBucket);
      await bucket.uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: mimeType, upsert: true),
      );
      return bucket.getPublicUrl(path);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<String> uploadVerificationDocument({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final validation = MediaValidator.validateDocument(
      byteLength: bytes.length,
      mimeType: mimeType,
    );
    if (validation != null) throw validation;
    try {
      final path = StoragePaths.verificationDocument(
        uid,
        _fileNameFor(mimeType),
      );
      await _client.storage
          .from(StoragePaths.verificationDocumentsBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: true),
          );
      // Private bucket: callers store the object path and request a signed URL
      // when the document needs to be viewed.
      return path;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<String> uploadPropertyImage({
    required String propertyId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final validation = MediaValidator.validateImage(
      byteLength: bytes.length,
      mimeType: mimeType,
    );
    if (validation != null) throw validation;
    try {
      final path = StoragePaths.propertyImage(
        propertyId,
        _fileNameFor(mimeType),
      );
      final bucket = _client.storage.from(StoragePaths.propertyImagesBucket);
      await bucket.uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: mimeType, upsert: true),
      );
      return bucket.getPublicUrl(path);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<String> getDownloadUrl(String path) async {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      throw const AppException(AppErrorCode.documentNotFound);
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    try {
      return await _client.storage
          .from(StoragePaths.verificationDocumentsBucket)
          .createSignedUrl(trimmed, 3600);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> deleteAtPath(String path) async {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      throw const AppException(AppErrorCode.storageDeleteFailed);
    }
    try {
      final target = _resolveBucketAndPath(trimmed);
      await _client.storage.from(target.bucket).remove(<String>[target.path]);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  _StorageTarget _resolveBucketAndPath(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.pathSegments.isNotEmpty) {
      final marker = uri.pathSegments.indexOf('public');
      if (marker >= 0 && marker + 2 < uri.pathSegments.length) {
        final bucket = uri.pathSegments[marker + 1];
        final objectPath = uri.pathSegments.sublist(marker + 2).join('/');
        return _StorageTarget(bucket, objectPath);
      }
    }
    if (raw.contains('/images/')) {
      return _StorageTarget(StoragePaths.propertyImagesBucket, raw);
    }
    if (raw.contains('/profile/')) {
      return _StorageTarget(StoragePaths.profileImagesBucket, raw);
    }
    return _StorageTarget(StoragePaths.verificationDocumentsBucket, raw);
  }

  String _fileNameFor(String mimeType) {
    final extension = switch (mimeType.toLowerCase()) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      'application/pdf' => 'pdf',
      _ => 'jpg',
    };
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return 'mgarh_$stamp.$extension';
  }
}

class _StorageTarget {
  const _StorageTarget(this.bucket, this.path);

  final String bucket;
  final String path;
}

class UnavailableMediaStorageService implements MediaStorageService {
  const UnavailableMediaStorageService();

  @override
  Future<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<String> uploadVerificationDocument({
    required String uid,
    required Uint8List bytes,
    required String mimeType,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<String> uploadPropertyImage({
    required String propertyId,
    required Uint8List bytes,
    required String mimeType,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<String> getDownloadUrl(String path) async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<void> deleteAtPath(String path) async {}
}
