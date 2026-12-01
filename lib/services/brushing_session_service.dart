import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brushing_session_model.dart';

/// Contrato de persistencia idempotente de sesiones para facilitar pruebas.
abstract interface class BrushingSessionRepository {
  String reserveSessionId();
  Future<void> saveSessionIdempotent(BrushingSessionModel session);
  Stream<List<BrushingSessionModel>> watchSessionsByChild({
    required String apoderadoUid,
    required String childId,
  });
}

/// Servicio idempotente para sesiones de cepillado en `brushing_sessions/{sessionId}`.
class BrushingSessionService implements BrushingSessionRepository {
  BrushingSessionService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final Set<String> _inFlightSessionIds = <String>{};

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('brushing_sessions');

  @override
  String reserveSessionId() => _collection.doc().id;

  /// Guarda o actualiza de forma idempotente un único documento por `sessionId`.
  /// Nunca usa `.add()`, evitando duplicados ante reintentos o fallos de cámara.
  @override
  Future<void> saveSessionIdempotent(BrushingSessionModel session) async {
    if (_inFlightSessionIds.contains(session.sessionId)) {
      return;
    }
    _inFlightSessionIds.add(session.sessionId);
    try {
      await _collection
          .doc(session.sessionId)
          .set(session.toMap(), SetOptions(merge: true));
    } finally {
      _inFlightSessionIds.remove(session.sessionId);
    }
  }

  @override
  Stream<List<BrushingSessionModel>> watchSessionsByChild({
    required String apoderadoUid,
    required String childId,
  }) {
    return _collection
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .where('childId', isEqualTo: childId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => BrushingSessionModel.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      return items;
    });
  }
}
