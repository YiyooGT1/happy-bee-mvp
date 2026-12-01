import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import '../models/brushing_session_model.dart';
import 'brushing_session_service.dart';
import 'camera_evidence_service.dart';

/// Definición de cada una de las 4 zonas bucales de cepillado con técnica de barrido.
class BrushingZoneInfo {
  final int index;
  final String title;
  final String shortLabel;
  final String sweepingInstruction;
  final bool sweepDownwards;

  const BrushingZoneInfo({
    required this.index,
    required this.title,
    required this.shortLabel,
    required this.sweepingInstruction,
    required this.sweepDownwards,
  });
}

enum BrushingPhase { ready, active, paused, saving, completed }

/// Coordinador puro/testeable de la sesión guiada de cepillado (`003`, `004`).
/// Garantiza disparo aleatorio único con cámara real, manejo resiliente de
/// permisos/fallos y guardado idempotente con `sessionId` reservado.
class BrushingSessionCoordinator {
  static const List<BrushingZoneInfo> zones = [
    BrushingZoneInfo(
      index: 0,
      title: 'Zona 1: Superior Derecha',
      shortLabel: 'Sup. Derecha',
      sweepingInstruction:
          'Movimiento de barrido de arriba hacia abajo, desde la encía hacia el diente (caras externas, internas y muelas).',
      sweepDownwards: true,
    ),
    BrushingZoneInfo(
      index: 1,
      title: 'Zona 2: Superior Izquierda',
      shortLabel: 'Sup. Izquierda',
      sweepingInstruction:
          'Repite el barrido suave de arriba hacia abajo cubriendo dientes frontales y molares superiores izquierdos.',
      sweepDownwards: true,
    ),
    BrushingZoneInfo(
      index: 2,
      title: 'Zona 3: Inferior Izquierda',
      shortLabel: 'Inf. Izquierda',
      sweepingInstruction:
          'Movimiento de barrido de abajo hacia arriba, desde la encía hacia el borde del diente.',
      sweepDownwards: false,
    ),
    BrushingZoneInfo(
      index: 3,
      title: 'Zona 4: Inferior Derecha',
      shortLabel: 'Inf. Derecha',
      sweepingInstruction:
          'Completa el barrido de abajo hacia arriba y repasa las superficies masticatorias.',
      sweepDownwards: false,
    ),
  ];

  BrushingSessionCoordinator({
    required this.apoderadoUid,
    required this.childId,
    required BrushingSessionRepository repository,
    required this.cameraGateway,
    int targetDurationSeconds =
        BrushingSessionModel.defaultTargetDurationSeconds,
    Random? random,
  })  : assert(targetDurationSeconds > 0),
        _repository = repository,
        _targetDurationSeconds = targetDurationSeconds,
        _random = random ?? Random(),
        sessionId = repository.reserveSessionId();

  final String apoderadoUid;
  final String childId;
  final BrushingSessionRepository _repository;
  final CameraEvidenceGateway cameraGateway;
  final Random _random;
  final String sessionId;

  int _targetDurationSeconds;
  int get targetDurationSeconds => _targetDurationSeconds;

  BrushingPhase _phase = BrushingPhase.ready;
  BrushingPhase get phase => _phase;

  int _elapsedSeconds = 0;
  int get elapsedSeconds => _elapsedSeconds;
  int get remainingSeconds =>
      (_targetDurationSeconds - _elapsedSeconds).clamp(0, _targetDurationSeconds);

  late int _captureTriggerSecond;
  int get captureTriggerSecond => _captureTriggerSecond;

  bool _cameraPermissionGranted = false;
  bool get cameraPermissionGranted => _cameraPermissionGranted;

  bool _captureTriggered = false;
  bool get captureTriggered => _captureTriggered;

  EvidenceStatus _evidenceStatus = EvidenceStatus.notTriggered;
  EvidenceStatus get evidenceStatus => _evidenceStatus;

  String? _evidenceStoragePath;
  String? get evidenceStoragePath => _evidenceStoragePath;

  String? _evidenceUrl;
  String? get evidenceUrl => _evidenceUrl;

  String? _evidenceErrorReason;
  String? get evidenceErrorReason => _evidenceErrorReason;

  String? _startedAtIso;
  Future<void>? _inFlightCaptureFuture;
  Future<BrushingSessionModel>? _saveFuture;
  BrushingSessionModel? _savedSession;
  BrushingSessionModel? get savedSession => _savedSession;

  /// Permite ajustar duración antes de iniciar (ej. 120 s estándar o modo demo).
  void setTargetDuration(int seconds) {
    if (_phase != BrushingPhase.ready || seconds <= 0) return;
    _targetDurationSeconds = seconds;
  }

  /// Índice de zona actual (0..3) según tiempo transcurrido.
  int get currentZoneIndex {
    if (_elapsedSeconds <= 0) return 0;
    final zoneSpan = _targetDurationSeconds / zones.length;
    final idx = (_elapsedSeconds / zoneSpan).floor();
    return idx.clamp(0, zones.length - 1);
  }

  BrushingZoneInfo get currentZone => zones[currentZoneIndex];

  /// Cantidad de zonas completadas (0..4).
  int get zonesCompleted {
    if (_elapsedSeconds >= _targetDurationSeconds) return zones.length;
    if (_elapsedSeconds <= 0) return 0;
    final zoneSpan = _targetDurationSeconds / zones.length;
    return (_elapsedSeconds / zoneSpan).floor().clamp(0, zones.length);
  }

  /// Segundos restantes de la zona activa actual.
  int get currentZoneRemainingSeconds {
    if (_elapsedSeconds >= _targetDurationSeconds) return 0;
    final zoneSpan = _targetDurationSeconds / zones.length;
    final zoneEnd = ((currentZoneIndex + 1) * zoneSpan).ceil();
    return (zoneEnd - _elapsedSeconds).clamp(0, _targetDurationSeconds);
  }

  /// Calcula un segundo aleatorio válido dentro de la ventana activa.
  static int pickRandomTriggerSecond(int totalDurationSeconds, Random random) {
    if (totalDurationSeconds <= 6) {
      return max(1, totalDurationSeconds ~/ 2);
    }
    final minSecond = max(3, (totalDurationSeconds * 0.20).round());
    final maxSecond = min(
      totalDurationSeconds - 3,
      max(minSecond + 1, (totalDurationSeconds * 0.80).round()),
    );
    return minSecond + random.nextInt((maxSecond - minSecond) + 1);
  }

  /// Solicita permiso de cámara al sistema y comienza la sesión activa.
  Future<bool> startSession() async {
    if (_phase != BrushingPhase.ready) return _cameraPermissionGranted;

    _cameraPermissionGranted = await cameraGateway.requestCameraPermission();
    _startedAtIso = DateTime.now().toUtc().toIso8601String();
    _captureTriggerSecond =
        pickRandomTriggerSecond(_targetDurationSeconds, _random);

    if (!_cameraPermissionGranted) {
      _evidenceStatus = EvidenceStatus.denied;
      _evidenceErrorReason = 'Permiso de cámara denegado por el usuario.';
    } else {
      _evidenceStatus = EvidenceStatus.notTriggered;
    }

    _phase = BrushingPhase.active;
    return _cameraPermissionGranted;
  }

  void pauseSession() {
    if (_phase == BrushingPhase.active) {
      _phase = BrushingPhase.paused;
    }
  }

  void resumeSession() {
    if (_phase == BrushingPhase.paused) {
      _phase = BrushingPhase.active;
    }
  }

  /// Avanza un segundo activo. Retorna `true` si alcanzó la duración objetivo.
  bool tickOneSecond({
    void Function(CameraController controller)? onPreviewReady,
    void Function()? onPreviewDisposing,
    void Function()? onEvidenceUpdated,
  }) {
    if (_phase != BrushingPhase.active) return false;

    _elapsedSeconds++;

    if (_cameraPermissionGranted &&
        !_captureTriggered &&
        _elapsedSeconds >= _captureTriggerSecond &&
        _elapsedSeconds < _targetDurationSeconds) {
      _captureTriggered = true;
      _inFlightCaptureFuture = _runCameraCapture(
        onPreviewReady: onPreviewReady,
        onPreviewDisposing: onPreviewDisposing,
        onEvidenceUpdated: onEvidenceUpdated,
      );
    }

    return _elapsedSeconds >= _targetDurationSeconds;
  }

  Future<void> _runCameraCapture({
    void Function(CameraController controller)? onPreviewReady,
    void Function()? onPreviewDisposing,
    void Function()? onEvidenceUpdated,
  }) async {
    final result = await cameraGateway.captureAndUploadEvidence(
      apoderadoUid: apoderadoUid,
      childId: childId,
      sessionId: sessionId,
      onPreviewReady: onPreviewReady,
      onPreviewDisposing: onPreviewDisposing,
    );

    _evidenceStatus = result.status;
    _evidenceStoragePath = result.storagePath;
    _evidenceUrl = result.downloadUrl;
    _evidenceErrorReason = result.errorReason;
    onEvidenceUpdated?.call();
  }

  /// Finaliza la sesión y la persiste una única vez de forma idempotente.
  /// Nunca falla ni bloquea el guardado si la cámara o Storage fallaron.
  Future<BrushingSessionModel> finishAndSave({
    required bool completedNaturally,
  }) {
    if (_saveFuture != null) {
      return _saveFuture!;
    }
    _saveFuture = _performFinishAndSave(completedNaturally: completedNaturally);
    return _saveFuture!;
  }

  Future<BrushingSessionModel> _performFinishAndSave({
    required bool completedNaturally,
  }) async {
    _phase = BrushingPhase.saving;

    if (_inFlightCaptureFuture != null) {
      try {
        await _inFlightCaptureFuture;
      } catch (e) {
        _evidenceStatus = EvidenceStatus.failed;
        _evidenceErrorReason = 'Fallo durante captura de evidencia: $e';
      }
    }

    final finalDuration = completedNaturally
        ? _targetDurationSeconds
        : _elapsedSeconds.clamp(0, _targetDurationSeconds);
    final finalZones = completedNaturally ? zones.length : zonesCompleted;
    final completionStatus = (completedNaturally ||
            finalDuration >= _targetDurationSeconds)
        ? BrushingCompletionStatus.completed
        : BrushingCompletionStatus.endedEarly;

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final session = BrushingSessionModel(
      sessionId: sessionId,
      apoderadoUid: apoderadoUid,
      childId: childId,
      durationSeconds: finalDuration,
      targetDurationSeconds: _targetDurationSeconds,
      zonesCompleted: finalZones,
      sessionStatus: completionStatus,
      evidenceStatus: _evidenceStatus,
      evidenceStoragePath: _evidenceStoragePath,
      evidenceUrl: _evidenceUrl,
      evidenceErrorReason: _evidenceErrorReason,
      startedAt: _startedAtIso ?? nowIso,
      completedAt: nowIso,
    );

    await _repository.saveSessionIdempotent(session);
    _savedSession = session;
    _phase = BrushingPhase.completed;
    return session;
  }
}
