import 'dart:io';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/brushing_session_model.dart';
import 'storage_service.dart';

/// Resultado controlado de la captura y subida de evidencia fotográfica.
class CameraCaptureResult {
  final EvidenceStatus status;
  final String? storagePath;
  final String? downloadUrl;
  final String? errorReason;

  const CameraCaptureResult({
    required this.status,
    this.storagePath,
    this.downloadUrl,
    this.errorReason,
  });
}

/// Abstracción para solicitar permiso y capturar evidencia real con cámara.
abstract interface class CameraEvidenceGateway {
  Future<bool> requestCameraPermission();
  Future<CameraCaptureResult> captureAndUploadEvidence({
    required String apoderadoUid,
    required String childId,
    required String sessionId,
    void Function(CameraController controller)? onPreviewReady,
    void Function()? onPreviewDisposing,
  });
}

/// Implementación real con cámara del dispositivo (`camera`) y Firebase Storage.
/// Nunca utiliza imágenes estáticas ni simulaciones; captura cualquier fallo
/// sin lanzar excepciones no controladas.
class DeviceCameraEvidenceGateway implements CameraEvidenceGateway {
  DeviceCameraEvidenceGateway({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  final StorageService _storageService;

  @override
  Future<bool> requestCameraPermission() async {
    try {
      final currentStatus = await Permission.camera.status;
      if (currentStatus.isGranted) return true;
      if (currentStatus.isPermanentlyDenied) return false;
      final requested = await Permission.camera.request();
      return requested.isGranted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<CameraCaptureResult> captureAndUploadEvidence({
    required String apoderadoUid,
    required String childId,
    required String sessionId,
    void Function(CameraController controller)? onPreviewReady,
    void Function()? onPreviewDisposing,
  }) async {
    CameraController? controller;
    try {
      final permissionStatus = await Permission.camera.status;
      if (!permissionStatus.isGranted) {
        return const CameraCaptureResult(
          status: EvidenceStatus.denied,
          errorReason: 'Permiso de cámara denegado por el usuario.',
        );
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        return const CameraCaptureResult(
          status: EvidenceStatus.failed,
          errorReason: 'No se encontró ninguna cámara física disponible.',
        );
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      onPreviewReady?.call(controller);

      // 5 segundos de vista previa activa y estabilización antes de tomar la foto.
      await Future<void>.delayed(const Duration(seconds: 5));
      final XFile capturedFile = await controller.takePicture();

      onPreviewDisposing?.call();
      await controller.dispose();
      controller = null;

      final upload = await _storageService
          .uploadBrushingEvidence(
            imageFile: File(capturedFile.path),
            apoderadoUid: apoderadoUid,
            childId: childId,
            sessionId: sessionId,
          )
          .timeout(const Duration(seconds: 25));

      return CameraCaptureResult(
        status: EvidenceStatus.captured,
        storagePath: upload.storagePath,
        downloadUrl: upload.downloadUrl,
      );
    } catch (e) {
      return CameraCaptureResult(
        status: EvidenceStatus.failed,
        errorReason: 'Fallo al capturar o subir evidencia: $e',
      );
    } finally {
      onPreviewDisposing?.call();
      if (controller != null) {
        try {
          await controller.dispose();
        } catch (_) {}
      }
    }
  }
}