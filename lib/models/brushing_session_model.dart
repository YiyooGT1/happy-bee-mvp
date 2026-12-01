/// Estado de la captura fotográfica aleatoria durante una sesión de cepillado.
enum EvidenceStatus {
  captured('captured'),
  denied('denied'),
  failed('failed'),
  notTriggered('not_triggered');

  const EvidenceStatus(this.value);
  final String value;

  static EvidenceStatus fromString(String? raw) {
    for (final status in EvidenceStatus.values) {
      if (status.value == raw) return status;
    }
    return EvidenceStatus.notTriggered;
  }
}

/// Estado de finalización de la sesión de cepillado.
enum BrushingCompletionStatus {
  completed('completed'),
  endedEarly('ended_early');

  const BrushingCompletionStatus(this.value);
  final String value;

  static BrushingCompletionStatus fromString(String? raw) {
    for (final status in BrushingCompletionStatus.values) {
      if (status.value == raw) return status;
    }
    return BrushingCompletionStatus.completed;
  }
}

/// Modelo de sesión guiada de cepillado (~2 min con barrido y 4 zonas) en `brushing_sessions/{sessionId}`.
/// Usa [sessionId] preasignado para garantizar escrituras idempotentes en Firestore.
class BrushingSessionModel {
  static const int defaultTargetDurationSeconds = 120;
  static const int totalZones = 4;
  static const String defaultTechnique = 'barrido';

  final String sessionId;
  final String apoderadoUid;
  final String childId;
  final int durationSeconds;
  final int targetDurationSeconds;
  final int zonesCompleted;
  final String technique;
  final BrushingCompletionStatus sessionStatus;
  final EvidenceStatus evidenceStatus;
  final String? evidenceStoragePath;
  final String? evidenceUrl;
  final String? evidenceErrorReason;
  final String startedAt;
  final String completedAt;

  const BrushingSessionModel({
    required this.sessionId,
    required this.apoderadoUid,
    required this.childId,
    required this.durationSeconds,
    this.targetDurationSeconds = defaultTargetDurationSeconds,
    required this.zonesCompleted,
    this.technique = defaultTechnique,
    this.sessionStatus = BrushingCompletionStatus.completed,
    required this.evidenceStatus,
    this.evidenceStoragePath,
    this.evidenceUrl,
    this.evidenceErrorReason,
    required this.startedAt,
    required this.completedAt,
  });

  BrushingSessionModel copyWith({
    String? sessionId,
    String? apoderadoUid,
    String? childId,
    int? durationSeconds,
    int? targetDurationSeconds,
    int? zonesCompleted,
    String? technique,
    BrushingCompletionStatus? sessionStatus,
    EvidenceStatus? evidenceStatus,
    String? evidenceStoragePath,
    String? evidenceUrl,
    String? evidenceErrorReason,
    String? startedAt,
    String? completedAt,
  }) {
    return BrushingSessionModel(
      sessionId: sessionId ?? this.sessionId,
      apoderadoUid: apoderadoUid ?? this.apoderadoUid,
      childId: childId ?? this.childId,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      targetDurationSeconds:
          targetDurationSeconds ?? this.targetDurationSeconds,
      zonesCompleted: zonesCompleted ?? this.zonesCompleted,
      technique: technique ?? this.technique,
      sessionStatus: sessionStatus ?? this.sessionStatus,
      evidenceStatus: evidenceStatus ?? this.evidenceStatus,
      evidenceStoragePath: evidenceStoragePath ?? this.evidenceStoragePath,
      evidenceUrl: evidenceUrl ?? this.evidenceUrl,
      evidenceErrorReason: evidenceErrorReason ?? this.evidenceErrorReason,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'apoderadoUid': apoderadoUid,
      'childId': childId,
      'durationSeconds': durationSeconds,
      'targetDurationSeconds': targetDurationSeconds,
      'zonesCompleted': zonesCompleted,
      'technique': technique,
      'sessionStatus': sessionStatus.value,
      'evidenceStatus': evidenceStatus.value,
      if (evidenceStoragePath != null)
        'evidenceStoragePath': evidenceStoragePath,
      if (evidenceUrl != null) 'evidenceUrl': evidenceUrl,
      if (evidenceErrorReason != null)
        'evidenceErrorReason': evidenceErrorReason,
      'startedAt': startedAt,
      'completedAt': completedAt,
    };
  }

  factory BrushingSessionModel.fromMap(
    Map<String, dynamic> map,
    String sessionId,
  ) {
    return BrushingSessionModel(
      sessionId: sessionId,
      apoderadoUid: (map['apoderadoUid'] ?? '') as String,
      childId: (map['childId'] ?? '') as String,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      targetDurationSeconds:
          (map['targetDurationSeconds'] as num?)?.toInt() ??
              defaultTargetDurationSeconds,
      zonesCompleted: (map['zonesCompleted'] as num?)?.toInt() ?? 0,
      technique: (map['technique'] ?? defaultTechnique) as String,
      sessionStatus: BrushingCompletionStatus.fromString(
        map['sessionStatus'] as String?,
      ),
      evidenceStatus: EvidenceStatus.fromString(
        (map['evidenceStatus'] ?? map['estadoEvidencia']) as String?,
      ),
      evidenceStoragePath: map['evidenceStoragePath'] as String?,
      evidenceUrl: map['evidenceUrl'] as String?,
      evidenceErrorReason: map['evidenceErrorReason'] as String?,
      startedAt: (map['startedAt'] ?? '') as String,
      completedAt: (map['completedAt'] ?? '') as String,
    );
  }
}
