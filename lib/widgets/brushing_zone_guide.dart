import 'package:flutter/material.dart';
import '../services/brushing_session_coordinator.dart';
import '../theme/app_theme.dart';

/// Guía visual interactiva de las 4 zonas bucales y movimiento de barrido.
class BrushingZoneGuide extends StatefulWidget {
  final BrushingZoneInfo activeZone;
  final int zonesCompleted;
  final int zoneRemainingSeconds;
  final bool isPaused;

  const BrushingZoneGuide({
    super.key,
    required this.activeZone,
    required this.zonesCompleted,
    required this.zoneRemainingSeconds,
    required this.isPaused,
  });

  @override
  State<BrushingZoneGuide> createState() => _BrushingZoneGuideState();
}

class _BrushingZoneGuideState extends State<BrushingZoneGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void didUpdateWidget(covariant BrushingZoneGuide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused && _sweepCtrl.isAnimating) {
      _sweepCtrl.stop();
    } else if (!widget.isPaused && !_sweepCtrl.isAnimating) {
      _sweepCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sweepCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zone = widget.activeZone;
    final zones = BrushingSessionCoordinator.zones;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Zona ${zone.index + 1} de 4',
                  style: const TextStyle(
                    fontFamily: HappyBeeTypography.titleFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: HappyBeeColors.happyBlue,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: HappyBeeColors.warmHoneyCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HappyBeeColors.logoYellow),
                  ),
                  child: Text(
                    '${widget.zoneRemainingSeconds}s en esta zona',
                    style: const TextStyle(
                      fontFamily: HappyBeeTypography.titleFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: HappyBeeColors.logoCharcoal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Mapa de 4 cuadrantes bucales
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.35,
              children: [
                _QuadrantTile(
                  zone: zones[0],
                  isActive: zone.index == 0,
                  isCompleted: widget.zonesCompleted > 0 && zone.index != 0,
                ),
                _QuadrantTile(
                  zone: zones[1],
                  isActive: zone.index == 1,
                  isCompleted: widget.zonesCompleted > 1 && zone.index != 1,
                ),
                _QuadrantTile(
                  zone: zones[3],
                  isActive: zone.index == 3,
                  isCompleted: widget.zonesCompleted > 3 && zone.index != 3,
                ),
                _QuadrantTile(
                  zone: zones[2],
                  isActive: zone.index == 2,
                  isCompleted: widget.zonesCompleted > 2 && zone.index != 2,
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Indicador animado de técnica de barrido
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: HappyBeeColors.lightIceBlue,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: HappyBeeColors.softSkyBlue),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 54,
                    child: AnimatedBuilder(
                      animation: _sweepCtrl,
                      builder: (_, _) {
                        final offsetY = zone.sweepDownwards
                            ? (_sweepCtrl.value * 16) - 8
                            : (8 - _sweepCtrl.value * 16);
                        return Transform.translate(
                          offset: Offset(0, offsetY),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                zone.sweepDownwards
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                color: HappyBeeColors.happyBlue,
                                size: 28,
                              ),
                              const Text(
                                'BARRIDO',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: HappyBeeColors.logoCharcoal,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.title,
                          style: const TextStyle(
                            fontFamily: HappyBeeTypography.titleFont,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: HappyBeeColors.happyBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          zone.sweepingInstruction,
                          style: const TextStyle(
                            fontSize: 13,
                            color: HappyBeeColors.logoCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuadrantTile extends StatelessWidget {
  final BrushingZoneInfo zone;
  final bool isActive;
  final bool isCompleted;

  const _QuadrantTile({
    required this.zone,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive
        ? HappyBeeColors.beeYellow
        : isCompleted
            ? HappyBeeColors.pastelBlue
            : HappyBeeColors.appBackground;
    final borderColor = isActive
        ? HappyBeeColors.happyBlue
        : HappyBeeColors.softSkyBlue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isActive ? 2 : 1),
      ),
      child: Row(
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle
                : isActive
                    ? Icons.cleaning_services_rounded
                    : Icons.radio_button_unchecked,
            size: 18,
            color: isActive
                ? HappyBeeColors.logoCharcoal
                : HappyBeeColors.happyBlue,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              zone.shortLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: HappyBeeTypography.titleFont,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: HappyBeeColors.logoCharcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
