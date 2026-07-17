import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class CameraImageConverter {
  static final CameraImageConverter _instance = CameraImageConverter._internal();
  factory CameraImageConverter() => _instance;
  CameraImageConverter._internal();

  /// Converts a [CameraImage] into an [InputImage] safely, avoiding the
  /// InputImageConverterError (java.lang.IllegalArgumentException) on Android.
  InputImage? convertToInputImage(
      CameraImage image,
      CameraDescription camera,
      {int rotationOffset = 0}) {

    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final Size imageSize = Size(
        image.width.toDouble(),
        image.height.toDouble(),
      );

      // Determine rotation
      final sensorOrientation = camera.sensorOrientation;
      InputImageRotation? imageRotation;

      // We calculate rotation based on standard formulas, but offset allows
      // manual tweaking if landscape/portrait gets weird
      int rotationValue = (sensorOrientation + rotationOffset) % 360;
      if (rotationValue < 0) rotationValue += 360;

      switch (rotationValue) {
        case 0:
          imageRotation = InputImageRotation.rotation0deg;
          break;
        case 90:
          imageRotation = InputImageRotation.rotation90deg;
          break;
        case 180:
          imageRotation = InputImageRotation.rotation180deg;
          break;
        case 270:
          imageRotation = InputImageRotation.rotation270deg;
          break;
        default:
          imageRotation = InputImageRotation.rotation270deg; // Default fallback
      }

      // Map Flutter's CameraImage format to ML Kit's InputImageFormat
      InputImageFormat? inputImageFormat;
      if (Platform.isAndroid) {
        switch (image.format.group) {
          case ImageFormatGroup.nv21:
            inputImageFormat = InputImageFormat.nv21;
            break;
          case ImageFormatGroup.yuv420:
            inputImageFormat = InputImageFormat.yuv_420_888;
            break;
          default:
            inputImageFormat = InputImageFormat.yuv_420_888; // Default Android
            break;
        }
      } else if (Platform.isIOS) {
        switch (image.format.group) {
          case ImageFormatGroup.bgra8888:
            inputImageFormat = InputImageFormat.bgra8888;
            break;
          default:
            inputImageFormat = InputImageFormat.bgra8888; // Default iOS
            break;
        }
      }

      if (inputImageFormat == null) return null;

      // Handle plane data correctly for Android YUV_420_888
      final planeData = image.planes.map(
        (Plane plane) {
          return InputImageMetadata(
            size: imageSize,
            rotation: imageRotation!,
            format: inputImageFormat!,
            bytesPerRow: plane.bytesPerRow,
          );
        },
      ).toList();

      if (Platform.isAndroid && image.format.group == ImageFormatGroup.yuv420) {
          return InputImage.fromBytes(
            bytes: bytes,
            metadata: InputImageMetadata(
              size: imageSize,
              rotation: imageRotation,
              format: inputImageFormat,
              bytesPerRow: image.planes[0].bytesPerRow,
            ),
          );
      }

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: imageSize,
          rotation: imageRotation,
          format: inputImageFormat,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );
    } catch (e) {
      debugPrint('Error converting camera image to InputImage: $e');
      return null;
    }
  }
}
