import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session_model.dart';
import 'package:happy_bee/models/child_profile_model.dart';
import 'package:happy_bee/screens/brushing_history_screen.dart';
import 'package:happy_bee/screens/brushing_session_screen.dart';
import 'package:happy_bee/services/brushing_session_coordinator.dart';
import 'package:happy_bee/services/brushing_session_service.dart';
import 'package:happy_bee/services/camera_evidence_service.dart';
import 'package:happy_bee/theme/app_theme.dart';

class _FakeSessionRepository implements BrushingSessionRepository {
  int idCounter = 0;
  final List<BrushingSessionModel> savedCalls = [];
  final StreamController<List<BrushingSessionModel>> _controller =
      StreamController<List<BrushingSessionModel>>.broadcast();

  void emitSessions(List<BrushingSessionModel> items) {
    _controller.add(items);
  }

  @override
  String reserveSessionId() => 'session-${++idCounter}';

  @override
  Future<void> saveSessionIdempotent(BrushingSessionModel session) async {
    savedCalls.add(session);
  }

  @override
  Stream<List<BrushingSessionModel>> watchSessionsByChild({
    required String apoderadoUid,
    required String childId,
  }) {
    return _controller.stream;
  }

  void dispose() {
    _controller.close();
  }
}

class _FakeCameraGateway implements CameraEvidenceGateway {
  _FakeCameraGateway({
    required this.grantPermission,
    required this.result,
  });

  final bool grantPermission;
  final CameraCaptureResult result;
  int captureInvocations = 0;

  @override
  Future<bool> requestCameraPermission() async => grantPermission;

  @override
  Future<CameraCaptureResult> captureAndUploadEvidence({
    required String apoderadoUid,
    required String childId,
    required String sessionId,
    void Function(CameraController controller)? onPreviewReady,
    void Function()? onPreviewDisposing,
  }) async {
    captureInvocations++;
    return result;
  }
}

ChildProfileModel _sampleChild() {
  return const ChildProfileModel(
    id: 'child-1',
    apoderadoUid: 'parent-1',
    apoderadoEmail: 'apoderado@happybee.cl',
    nombre: 'Sofía',
    apellido: 'Vega',
    fechaNacimiento: '2017-05-10',
    edad: 9,
    sexo: 'Femenino',
    avatar: 'bee_happy',
    createdAt: '2026-11-26T20:00:00.000Z',
    updatedAt: '2026-11-26T20:00:00.000Z',
  );
}

void main() {
  group('BrushingSessionCoordinator', () {
    test('pickRandomTriggerSecond stays inside active window for 120s and 20s', () {
      final random = Random(42);
      for (var i = 0; i < 30; i++) {
        final sec120 = BrushingSessionCoordinator.pickRandomTriggerSecond(120, random);
        expect(sec120, inInclusiveRange(24, 96));

        final sec20 = BrushingSessionCoordinator.pickRandomTriggerSecond(20, random);
        expect(sec20, inInclusiveRange(4, 16));
      }
    });

    test('progresses across 4 zones and saves idempotently with captured photo', () async {
      final repo = _FakeSessionRepository();
      final gateway = _FakeCameraGateway(
        grantPermission: true,
        result: const CameraCaptureResult(
          status: EvidenceStatus.captured,
          storagePath: 'evidences/parent-1/child-1/session-1.jpg',
          downloadUrl: 'https://example.com/photo.jpg',
        ),
      );

      final coordinator = BrushingSessionCoordinator(
        apoderadoUid: 'parent-1',
        childId: 'child-1',
        repository: repo,
        cameraGateway: gateway,
        targetDurationSeconds: 20,
        random: Random(1),
      );

      expect(coordinator.sessionId, 'session-1');
      final granted = await coordinator.startSession();
      expect(granted, isTrue);
      expect(coordinator.currentZoneIndex, 0);

      for (var s = 1; s <= 20; s++) {
        if (s == 5) {
          coordinator.pauseSession();
          // No avanza ni dispara mientras está en pausa
          expect(coordinator.tickOneSecond(), isFalse);
          coordinator.resumeSession();
        }
        final reachedEnd = coordinator.tickOneSecond();
        if (s < 20) expect(reachedEnd, isFalse);
        if (s == 20) expect(reachedEnd, isTrue);
      }

      expect(gateway.captureInvocations, 1);
      expect(coordinator.zonesCompleted, 4);

      // Invocación concurrente / duplicada de guardado solo persiste una vez
      final first = coordinator.finishAndSave(completedNaturally: true);
      final second = coordinator.finishAndSave(completedNaturally: true);
      final results = await Future.wait([first, second]);

      expect(repo.savedCalls.length, 1);
      expect(results[0].sessionId, 'session-1');
      expect(results[1].sessionId, 'session-1');
      expect(repo.savedCalls.single.evidenceStatus, EvidenceStatus.captured);
      expect(
        repo.savedCalls.single.evidenceStoragePath,
        'evidences/parent-1/child-1/session-1.jpg',
      );
      expect(
        repo.savedCalls.single.sessionStatus,
        BrushingCompletionStatus.completed,
      );
      repo.dispose();
    });

    test('denied camera permission never blocks saving and creates single record', () async {
      final repo = _FakeSessionRepository();
      final gateway = _FakeCameraGateway(
        grantPermission: false,
        result: const CameraCaptureResult(status: EvidenceStatus.denied),
      );

      final coordinator = BrushingSessionCoordinator(
        apoderadoUid: 'parent-1',
        childId: 'child-1',
        repository: repo,
        cameraGateway: gateway,
        targetDurationSeconds: 20,
      );

      final granted = await coordinator.startSession();
      expect(granted, isFalse);
      expect(coordinator.evidenceStatus, EvidenceStatus.denied);

      for (var s = 0; s < 20; s++) {
        coordinator.tickOneSecond();
      }

      expect(gateway.captureInvocations, 0);
      final saved = await coordinator.finishAndSave(completedNaturally: true);
      expect(repo.savedCalls.length, 1);
      expect(saved.evidenceStatus, EvidenceStatus.denied);
      expect(saved.durationSeconds, 20);
      expect(saved.zonesCompleted, 4);
      repo.dispose();
    });

    test('camera or storage failure saves session with EvidenceStatus.failed', () async {
      final repo = _FakeSessionRepository();
      final gateway = _FakeCameraGateway(
        grantPermission: true,
        result: const CameraCaptureResult(
          status: EvidenceStatus.failed,
          errorReason: 'Sin conexión a Storage',
        ),
      );

      final coordinator = BrushingSessionCoordinator(
        apoderadoUid: 'parent-1',
        childId: 'child-1',
        repository: repo,
        cameraGateway: gateway,
        targetDurationSeconds: 20,
      );

      await coordinator.startSession();
      for (var s = 0; s < 10; s++) {
        coordinator.tickOneSecond();
      }

      final saved = await coordinator.finishAndSave(completedNaturally: false);
      expect(repo.savedCalls.length, 1);
      expect(saved.sessionStatus, BrushingCompletionStatus.endedEarly);
      expect(saved.durationSeconds, 10);
      expect(saved.zonesCompleted, 2);
      if (coordinator.captureTriggered) {
        expect(saved.evidenceStatus, EvidenceStatus.failed);
      }
      repo.dispose();
    });
  });

  group('Brushing UI widgets', () {
    testWidgets('BrushingSessionScreen renders configurable durations and completes when permission denied', (
      WidgetTester tester,
    ) async {
      final repo = _FakeSessionRepository();
      final gateway = _FakeCameraGateway(
        grantPermission: false,
        result: const CameraCaptureResult(status: EvidenceStatus.denied),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: HappyBeeTheme.lightTheme,
          home: BrushingSessionScreen(
            child: _sampleChild(),
            apoderadoUid: 'parent-1',
            repository: repo,
            cameraGateway: gateway,
          ),
        ),
      );

      expect(find.text('2 min (120s)'), findsOneWidget);
      expect(find.text('Demo rápido (20s)'), findsOneWidget);

      await tester.tap(find.text('Demo rápido (20s)'));
      await tester.pump();
      await tester.tap(find.text('Comenzar cepillado'));
      await tester.pump();

      expect(find.text('Zona 1 de 4'), findsOneWidget);
      expect(find.text('Pausar'), findsOneWidget);

      await tester.tap(find.text('Finalizar'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Finalizar y guardar'));
      await tester.pumpAndSettle();

      expect(find.text('¡Excelente cepillado!'), findsOneWidget);
      expect(find.text('Permiso denegado'), findsOneWidget);
      expect(repo.savedCalls.length, 1);
      repo.dispose();
    });

    testWidgets('BrushingHistoryScreen renders sessions and evidence states', (
      WidgetTester tester,
    ) async {
      final repo = _FakeSessionRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: HappyBeeTheme.lightTheme,
          home: BrushingHistoryScreen(
            child: _sampleChild(),
            apoderadoUid: 'parent-1',
            repository: repo,
          ),
        ),
      );

      repo.emitSessions([
        const BrushingSessionModel(
          sessionId: 's-1',
          apoderadoUid: 'parent-1',
          childId: 'child-1',
          durationSeconds: 120,
          targetDurationSeconds: 120,
          zonesCompleted: 4,
          sessionStatus: BrushingCompletionStatus.completed,
          evidenceStatus: EvidenceStatus.captured,
          evidenceStoragePath: 'evidences/parent-1/child-1/s-1.jpg',
          startedAt: '2026-11-26T19:00:00.000Z',
          completedAt: '2026-11-26T19:02:00.000Z',
        ),
        const BrushingSessionModel(
          sessionId: 's-2',
          apoderadoUid: 'parent-1',
          childId: 'child-1',
          durationSeconds: 60,
          targetDurationSeconds: 120,
          zonesCompleted: 2,
          sessionStatus: BrushingCompletionStatus.endedEarly,
          evidenceStatus: EvidenceStatus.denied,
          startedAt: '2026-11-26T18:00:00.000Z',
          completedAt: '2026-11-26T18:01:00.000Z',
        ),
      ]);

      await tester.pumpAndSettle();
      expect(find.text('Evidencia capturada'), findsOneWidget);
      expect(find.text('Permiso denegado'), findsOneWidget);
      expect(find.text('Completada'), findsOneWidget);
      expect(find.text('Finalizada antes'), findsOneWidget);

      repo.dispose();
    });
  });
}
