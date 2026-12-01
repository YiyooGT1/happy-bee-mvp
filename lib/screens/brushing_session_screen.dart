import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../models/brushing_session_model.dart';
import '../models/child_profile_model.dart';
import '../services/brushing_session_coordinator.dart';
import '../services/brushing_session_service.dart';
import '../services/camera_evidence_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/brushing_session_card.dart';
import '../widgets/brushing_zone_guide.dart';
import '../widgets/child_avatar_widget.dart';
import 'brushing_history_screen.dart';

/// Pantalla de sesión guiada de cepillado (~2 min con barrido y 4 zonas)
/// con captura aleatoria mediante cámara real y guardado idempotente.
class BrushingSessionScreen extends StatefulWidget {
  final ChildProfileModel child;
  final String apoderadoUid;
  final BrushingSessionRepository? repository;
  final CameraEvidenceGateway? cameraGateway;

  const BrushingSessionScreen({
    super.key,
    required this.child,
    required this.apoderadoUid,
    this.repository,
    this.cameraGateway,
  });

  @override
  State<BrushingSessionScreen> createState() => _BrushingSessionScreenState();
}

class _BrushingSessionScreenState extends State<BrushingSessionScreen> {
  static const List<({int seconds, String label})> _durationPresets = [
    (seconds: 120, label: '2 min (120s)'),
    (seconds: 40, label: 'Demo (40s)'),
    (seconds: 20, label: 'Demo rápido (20s)'),
  ];

  late final BrushingSessionRepository _repository =
      widget.repository ?? BrushingSessionService();
  late final CameraEvidenceGateway _cameraGateway =
      widget.cameraGateway ?? DeviceCameraEvidenceGateway();
  late final BrushingSessionCoordinator _coordinator =
      BrushingSessionCoordinator(
        apoderadoUid: widget.apoderadoUid,
        childId: widget.child.id,
        repository: _repository,
        cameraGateway: _cameraGateway,
      );

  Timer? _timer;
  CameraController? _previewController;
  String? _saveError;

  @override
  void dispose() {
    _timer?.cancel();
    _previewController = null;
    super.dispose();
  }

  void _startTimerLoop() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final reachedEnd = _coordinator.tickOneSecond(
        onPreviewReady: (controller) {
          if (mounted) {
            setState(() => _previewController = controller);
          }
        },
        onPreviewDisposing: () {
          if (mounted) {
            setState(() => _previewController = null);
          }
        },
        onEvidenceUpdated: () {
          if (mounted) setState(() {});
        },
      );

      setState(() {});
      if (reachedEnd) {
        _timer?.cancel();
        _finishSession(completedNaturally: true);
      }
    });
  }

  Future<void> _startSession() async {
    final granted = await _coordinator.startSession();
    if (!mounted) return;

    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permiso de cámara denegado. La sesión continuará y se guardará sin fotografía.',
          ),
        ),
      );
    }

    setState(() {});
    _startTimerLoop();
  }

  void _togglePause() {
    if (_coordinator.phase == BrushingPhase.active) {
      _timer?.cancel();
      _coordinator.pauseSession();
    } else if (_coordinator.phase == BrushingPhase.paused) {
      _coordinator.resumeSession();
      _startTimerLoop();
    }
    setState(() {});
  }

  Future<void> _confirmAndFinishEarly() async {
    final shouldFinish = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Finalizar sesión ahora?'),
        content: const Text(
          'Se guardará tu progreso actual en el historial del apoderado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Seguir cepillando'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Finalizar y guardar'),
          ),
        ],
      ),
    );

    if (shouldFinish == true && mounted) {
      _timer?.cancel();
      await _finishSession(completedNaturally: false);
    }
  }

  Future<void> _finishSession({required bool completedNaturally}) async {
    setState(() => _saveError = null);
    try {
      await _coordinator.finishAndSave(completedNaturally: completedNaturally);
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saveError =
            'No se pudo guardar en Firestore. Puedes reintentar sin duplicar la sesión: $e';
      });
    }
  }

  Future<bool> _confirmDiscardExit() async {
    if (_coordinator.phase == BrushingPhase.ready ||
        _coordinator.phase == BrushingPhase.completed) {
      return true;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Salir sin guardar?'),
        content: const Text(
          'Si sales ahora se cancelará la sesión actual sin guardarse en el historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Continuar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Salir sin guardar'),
          ),
        ],
      ),
    );
    return shouldDiscard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final phase = _coordinator.phase;

    return PopScope(
      canPop: phase == BrushingPhase.ready || phase == BrushingPhase.completed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final allowPop = await _confirmDiscardExit();
        if (allowPop && mounted) {
          _timer?.cancel();
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Cepillado Guiado')),
        bottomNavigationBar: (phase == BrushingPhase.active ||
                phase == BrushingPhase.paused)
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _togglePause,
                          icon: Icon(
                            phase == BrushingPhase.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                          label: Text(
                            phase == BrushingPhase.paused
                                ? 'Reanudar'
                                : 'Pausar',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _confirmAndFinishEarly,
                          icon: const Icon(Icons.flag_outlined),
                          label: const Text('Finalizar'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ChildBanner(child: widget.child),
                const SizedBox(height: 16),
                if (phase == BrushingPhase.ready) _buildReadyView(),
                if (phase == BrushingPhase.active ||
                    phase == BrushingPhase.paused)
                  _buildActiveView(),
                if (phase == BrushingPhase.saving) _buildSavingView(),
                if (phase == BrushingPhase.completed) _buildCompletedView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReadyView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: HappyBeeColors.warmHoneyCream,
          child: const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Listos para cepillar?',
                  style: TextStyle(
                    fontFamily: HappyBeeTypography.titleFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: HappyBeeColors.happyBlue,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '• Recorreremos 4 zonas de la boca con técnica de barrido.\n'
                  '• Durante la sesión se solicitará permiso de cámara para tomar 1 foto aleatoria real como evidencia.\n'
                  '• Si niegas el permiso o falla la cámara, la sesión se guardará igual sin evidencia.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Duración de la sesión',
          style: TextStyle(
            fontFamily: HappyBeeTypography.titleFont,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _durationPresets.map((preset) {
            final selected =
                _coordinator.targetDurationSeconds == preset.seconds;
            return ChoiceChip(
              label: Text(preset.label),
              selected: selected,
              selectedColor: HappyBeeColors.beeYellow,
              onSelected: (_) {
                setState(() => _coordinator.setTargetDuration(preset.seconds));
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _startSession,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Comenzar cepillado'),
        ),
      ],
    );
  }

  Widget _buildActiveView() {
    final isPaused = _coordinator.phase == BrushingPhase.paused;
    final progress = _coordinator.elapsedSeconds /
        _coordinator.targetDurationSeconds.clamp(1, 3600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: HappyBeeColors.warmHoneyCream,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: Column(
              children: [
                Text(
                  HappyBeeFormatters.formatDurationClock(
                    _coordinator.remainingSeconds,
                  ),
                  style: const TextStyle(
                    fontFamily: HappyBeeTypography.titleFont,
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: HappyBeeColors.happyBlue,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: HappyBeeColors.pastelBlue,
                  color: HappyBeeColors.happyBlue,
                ),
                const SizedBox(height: 10),
                _EvidenceStatusBanner(
                  permissionGranted: _coordinator.cameraPermissionGranted,
                  evidenceStatus: _coordinator.evidenceStatus,
                ),
              ],
            ),
          ),
        ),
        if (_previewController != null &&
            _previewController!.value.isInitialized) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  const Text(
                    '¡Sonríe! Capturando evidencia real...',
                    style: TextStyle(
                      fontFamily: HappyBeeTypography.titleFont,
                      fontWeight: FontWeight.w700,
                      color: HappyBeeColors.happyBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 180,
                      child: CameraPreview(_previewController!),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        BrushingZoneGuide(
          activeZone: _coordinator.currentZone,
          zonesCompleted: _coordinator.zonesCompleted,
          zoneRemainingSeconds: _coordinator.currentZoneRemainingSeconds,
          isPaused: isPaused,
        ),
      ],
    );
  }

  Widget _buildSavingView() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            if (_saveError == null) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'Guardando sesión de cepillado...',
                style: TextStyle(
                  fontFamily: HappyBeeTypography.titleFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ] else ...[
              const Icon(Icons.cloud_off, size: 44, color: Colors.red),
              const SizedBox(height: 12),
              Text(_saveError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _finishSession(
                  completedNaturally:
                      _coordinator.elapsedSeconds >=
                      _coordinator.targetDurationSeconds,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar guardado'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedView() {
    final session = _coordinator.savedSession;
    if (session == null) return const SizedBox.shrink();

    final badge = BrushingSessionCard.evidenceBadgeStyle(session.evidenceStatus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: HappyBeeColors.warmHoneyCream,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 58,
                  color: HappyBeeColors.happyBlue,
                ),
                const SizedBox(height: 10),
                const Text(
                  '¡Excelente cepillado!',
                  style: TextStyle(
                    fontFamily: HappyBeeTypography.displayFont,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: HappyBeeColors.happyBlue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Duración: ${HappyBeeFormatters.formatDurationClock(session.durationSeconds)} · '
                  '${session.zonesCompleted}/4 zonas · Técnica: ${session.technique}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: badge.bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badge.icon, size: 16, color: badge.textColor),
                      const SizedBox(width: 6),
                      Text(
                        badge.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: badge.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BrushingHistoryScreen(
                  child: widget.child,
                  apoderadoUid: widget.apoderadoUid,
                  repository: _repository,
                ),
              ),
            );
          },
          icon: const Icon(Icons.history),
          label: const Text('Ver historial del niño'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, session),
          child: const Text('Volver al panel'),
        ),
      ],
    );
  }
}

class _ChildBanner extends StatelessWidget {
  final ChildProfileModel child;

  const _ChildBanner({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ChildAvatarWidget(avatarId: child.avatar, isSelected: true),
        title: Text(
          child.nombreCompleto,
          style: const TextStyle(
            fontFamily: HappyBeeTypography.titleFont,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text('${child.edad} años · Técnica de barrido (4 zonas)'),
      ),
    );
  }
}

class _EvidenceStatusBanner extends StatelessWidget {
  final bool permissionGranted;
  final EvidenceStatus evidenceStatus;

  const _EvidenceStatusBanner({
    required this.permissionGranted,
    required this.evidenceStatus,
  });

  @override
  Widget build(BuildContext context) {
    String text;
    IconData icon;
    if (evidenceStatus == EvidenceStatus.captured) {
      text = 'Evidencia fotográfica capturada';
      icon = Icons.check_circle_outline;
    } else if (!permissionGranted || evidenceStatus == EvidenceStatus.denied) {
      text = 'Sin permiso de cámara — se guardará sin foto';
      icon = Icons.no_photography_outlined;
    } else if (evidenceStatus == EvidenceStatus.failed) {
      text = 'No se pudo capturar foto — la sesión continúa';
      icon = Icons.info_outline;
    } else {
      text = 'Cámara lista para captura aleatoria en sesión activa';
      icon = Icons.camera_alt_outlined;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: HappyBeeColors.happyBlue),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
