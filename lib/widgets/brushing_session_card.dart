import 'package:flutter/material.dart';
import '../models/brushing_session_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Tarjeta resumida de una sesión de cepillado + modal de detalle con evidencia.
class BrushingSessionCard extends StatelessWidget {
  final BrushingSessionModel session;
  final StorageService? storageService;

  const BrushingSessionCard({
    super.key,
    required this.session,
    this.storageService,
  });

  static ({String label, Color bgColor, Color textColor, IconData icon})
      evidenceBadgeStyle(EvidenceStatus status) {
    switch (status) {
      case EvidenceStatus.captured:
        return (
          label: 'Evidencia capturada',
          bgColor: HappyBeeColors.pastelBlue,
          textColor: HappyBeeColors.happyBlue,
          icon: Icons.camera_alt_rounded,
        );
      case EvidenceStatus.denied:
        return (
          label: 'Permiso denegado',
          bgColor: HappyBeeColors.warmHoneyCream,
          textColor: HappyBeeColors.logoCharcoal,
          icon: Icons.no_photography_outlined,
        );
      case EvidenceStatus.failed:
        return (
          label: 'Sin captura (error)',
          bgColor: const Color(0xFFFDECEC),
          textColor: const Color(0xFF9E2A2B),
          icon: Icons.warning_amber_rounded,
        );
      case EvidenceStatus.notTriggered:
        return (
          label: 'Sin captura',
          bgColor: HappyBeeColors.lightIceBlue,
          textColor: HappyBeeColors.logoCharcoal,
          icon: Icons.photo_camera_back_outlined,
        );
    }
  }

  static String sessionStatusLabel(BrushingCompletionStatus status) {
    switch (status) {
      case BrushingCompletionStatus.completed:
        return 'Completada';
      case BrushingCompletionStatus.endedEarly:
        return 'Finalizada antes';
    }
  }

  @override
  Widget build(BuildContext context) {
    final badge = evidenceBadgeStyle(session.evidenceStatus);
    final statusLabel = sessionStatusLabel(session.sessionStatus);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showDetailSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    HappyBeeFormatters.formatIsoDateTime(session.completedAt),
                    style: const TextStyle(
                      fontFamily: HappyBeeTypography.titleFont,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: HappyBeeColors.happyBlue,
                    ),
                  ),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: session.sessionStatus ==
                              BrushingCompletionStatus.completed
                          ? Colors.green.shade700
                          : HappyBeeColors.mediumSkyBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${HappyBeeFormatters.formatDurationClock(session.durationSeconds)} / ${HappyBeeFormatters.formatDurationClock(session.targetDurationSeconds)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 14),
                  const Icon(Icons.grid_view_rounded, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${session.zonesCompleted}/4 zonas',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badge.bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badge.icon, size: 15, color: badge.textColor),
                    const SizedBox(width: 6),
                    Text(
                      badge.label,
                      style: TextStyle(
                        fontSize: 12,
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
    );
  }

  void _showDetailSheet(BuildContext context) {
    final badge = evidenceBadgeStyle(session.evidenceStatus);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SessionDetailSheet(
        session: session,
        badge: badge,
        storageService: storageService,
      ),
    );
  }
}

class _SessionDetailSheet extends StatefulWidget {
  final BrushingSessionModel session;
  final ({String label, Color bgColor, Color textColor, IconData icon}) badge;
  final StorageService? storageService;

  const _SessionDetailSheet({
    required this.session,
    required this.badge,
    this.storageService,
  });

  @override
  State<_SessionDetailSheet> createState() => _SessionDetailSheetState();
}

class _SessionDetailSheetState extends State<_SessionDetailSheet> {
  String? _resolvedUrl;
  bool _loadingUrl = false;

  @override
  void initState() {
    super.initState();
    _resolvedUrl = widget.session.evidenceUrl;
    if (_resolvedUrl == null &&
        widget.session.evidenceStatus == EvidenceStatus.captured &&
        widget.session.evidenceStoragePath != null) {
      _resolveStorageUrl();
    }
  }

  Future<void> _resolveStorageUrl() async {
    setState(() => _loadingUrl = true);
    try {
      final storage = widget.storageService ?? StorageService();
      final url = await storage.getEvidenceDownloadUrl(
        widget.session.evidenceStoragePath!,
      );
      if (!mounted) return;
      setState(() => _resolvedUrl = url);
    } catch (_) {
      // Silencioso: la UI muestra estado sin bloquear.
    } finally {
      if (mounted) setState(() => _loadingUrl = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: HappyBeeColors.softSkyBlue,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Detalle de sesión',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Fecha y hora',
            value: HappyBeeFormatters.formatIsoDateTime(session.completedAt),
          ),
          _DetailRow(
            label: 'Estado de sesión',
            value: BrushingSessionCard.sessionStatusLabel(session.sessionStatus),
          ),
          _DetailRow(
            label: 'Duración',
            value:
                '${HappyBeeFormatters.formatDurationClock(session.durationSeconds)} (meta ${HappyBeeFormatters.formatDurationClock(session.targetDurationSeconds)})',
          ),
          _DetailRow(
            label: 'Zonas completadas',
            value: '${session.zonesCompleted} de 4 (${session.technique})',
          ),
          _DetailRow(label: 'Evidencia', value: widget.badge.label),
          if (session.evidenceErrorReason != null &&
              session.evidenceStatus != EvidenceStatus.captured) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HappyBeeColors.lightIceBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                session.evidenceErrorReason!,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
          if (session.evidenceStatus == EvidenceStatus.captured) ...[
            const SizedBox(height: 14),
            if (_loadingUrl)
              const Center(child: CircularProgressIndicator())
            else if (_resolvedUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: Image.network(
                    _resolvedUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (_, _, _) => Container(
                      height: 120,
                      color: HappyBeeColors.lightIceBlue,
                      alignment: Alignment.center,
                      child: const Text(
                        'No se pudo cargar la fotografía de evidencia.',
                      ),
                    ),
                  ),
                ),
              )
            else
              const Text(
                'Evidencia registrada en Storage sin URL pública disponible.',
                style: TextStyle(fontSize: 13),
              ),
          ],
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
