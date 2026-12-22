import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../config/app_config.dart';
import '../constants/storage_paths.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';

/// Client-side media validation. Storage rules independently enforce size and
/// content type; this layer just gives fast, localized feedback.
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

class FirebaseMediaStorageService implements MediaStorageService {
  FirebaseMediaStorageService(this._storage);

  final FirebaseStorage _storage;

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
      final reference = _storage.ref(path);
      final task = await reference.putData(
        bytes,
        SettableMetadata(contentType: mimeType),
      );
      return await task.ref.getDownloadURL();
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
      final reference = _storage.ref(path);
      final task = await reference.putData(
        bytes,
        SettableMetadata(contentType: mimeType),
      );
      return task.ref.fullPath;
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
      final reference = _storage.ref(path);
      final task = await reference.putData(
        bytes,
        SettableMetadata(contentType: mimeType),
      );
      return await task.ref.getDownloadURL();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<String> getDownloadUrl(String path) async {
    if (path.trim().isEmpty) {
      throw const AppException(AppErrorCode.documentNotFound);
    }
    try {
      return await _storage.ref(path).getDownloadURL();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> deleteAtPath(String path) async {
    if (path.trim().isEmpty) {
      throw const AppException(AppErrorCode.storageDeleteFailed);
    }
    try {
      await _storage.ref(path).delete();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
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
