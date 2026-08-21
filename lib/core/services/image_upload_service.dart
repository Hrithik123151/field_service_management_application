import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ImageUploadService {
  final Dio dio;

  final ImagePicker _picker = ImagePicker();

  ImageUploadService(this.dio);



  Future<File?> captureImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
    );

    if (image == null) {
      return null;
    }

    final originalFile = File(image.path);

    return await compressImage(originalFile);
  }



  Future<File?> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (image == null) {
      return null;
    }

    final originalFile = File(image.path);

    return await compressImage(originalFile);
  }



  Future<File> compressImage(File file) async {
    final directory =
    await getTemporaryDirectory();

    final targetPath =
        '${directory.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final compressedFile =
    await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      minWidth: 1280,
      minHeight: 1280,
      format: CompressFormat.jpeg,
    );

    if (compressedFile == null) {
      throw Exception(
        'Image compression failed',
      );
    }

    return File(compressedFile.path);
  }



  Future<void> uploadImage({
    required int jobId,
    required File image,
    required Function(double progress) onProgress,
  }) async {
    try {
      final fileName =
          image.path.split('/').last;

      final formData = FormData.fromMap({
        'jobId': jobId,
        'file': await MultipartFile.fromFile(
          image.path,
          filename: fileName,
        ),
      });

      await dio.post(
        '/jobs/$jobId/attachments',
        data: formData,



        onSendProgress: (sent, total) {
          if (total <= 0) {
            return;
          }

          final progress =
              sent / total;

          onProgress(progress);
        },
      );
    } on DioException catch (e) {
      throw Exception(
        e.message ??
            'Image upload failed',
      );
    }
  }



  Future<void> uploadImageWithRetry({
    required int jobId,
    required File image,
    required Function(double progress) onProgress,
    int maxRetries = 3,
  }) async {
    int attempt = 0;

    while (attempt < maxRetries) {
      try {
        attempt++;

        print(
          'IMAGE UPLOAD ATTEMPT: '
              '$attempt/$maxRetries',
        );

        await uploadImage(
          jobId: jobId,
          image: image,
          onProgress: onProgress,
        );

        print(
          'IMAGE UPLOAD SUCCESS',
        );

        return;
      } catch (e) {
        print(
          'IMAGE UPLOAD FAILED: $e',
        );

        if (attempt >= maxRetries) {
          rethrow;
        }

        // Retry se pehle thoda wait
        await Future.delayed(
          const Duration(seconds: 2),
        );
      }
    }
  }
}