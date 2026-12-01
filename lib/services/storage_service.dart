import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Servicio de almacenamiento seguro en Firebase Storage para evidencias de cepillado.
/// Ruta estandarizada por propietario: `evidences/{apoderadoUid}/{childId}/{sessionId}.jpg`.
class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  static String buildEvidencePath({
    required String apoderadoUid,
    required String childId,
    required String sessionId,
  }) {
    return 'evidences/$apoderadoUid/$childId/$sessionId.jpg';
  }

  /// Sube una captura real de cámara asociada a la sesión y retorna su ruta y URL.
  Future<({String storagePath, String downloadUrl})> uploadBrushingEvidence({
    required File imageFile,
    required String apoderadoUid,
    required String childId,
    required String sessionId,
  }) async {
    final storagePath = buildEvidencePath(
      apoderadoUid: apoderadoUid,
      childId: childId,
      sessionId: sessionId,
    );
    final ref = _storage.ref().child(storagePath);
    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      customMetadata: {
        'apoderadoUid': apoderadoUid,
        'childId': childId,
        'sessionId': sessionId,
      },
    );

    await ref.putFile(imageFile, metadata);
    final downloadUrl = await ref.getDownloadURL();
    return (storagePath: storagePath, downloadUrl: downloadUrl);
  }

  /// Obtiene la URL de descarga autenticada para una evidencia existente.
  Future<String> getEvidenceDownloadUrl(String storagePath) {
    return _storage.ref().child(storagePath).getDownloadURL();
  }
}
