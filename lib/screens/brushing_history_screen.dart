import 'package:flutter/material.dart';
import '../models/brushing_session_model.dart';
import '../models/child_profile_model.dart';
import '../services/brushing_session_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brushing_session_card.dart';
import '../widgets/child_avatar_widget.dart';

/// Historial completo de sesiones de cepillado de un perfil infantil (`Spec 005`).
class BrushingHistoryScreen extends StatelessWidget {
  final ChildProfileModel child;
  final String apoderadoUid;
  final BrushingSessionRepository? repository;
  final StorageService? storageService;

  const BrushingHistoryScreen({
    super.key,
    required this.child,
    required this.apoderadoUid,
    this.repository,
    this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? BrushingSessionService();

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Cepillados')),
      body: StreamBuilder<List<BrushingSessionModel>>(
        stream: repo.watchSessionsByChild(
          apoderadoUid: apoderadoUid,
          childId: child.id,
        ),
        builder: (context, snapshot) {
          final sessions = snapshot.data ?? const <BrushingSessionModel>[];

          return ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              Card(
                color: HappyBeeColors.warmHoneyCream,
                child: ListTile(
                  leading: ChildAvatarWidget(
                    avatarId: child.avatar,
                    isSelected: true,
                  ),
                  title: Text(
                    child.nombreCompleto,
                    style: const TextStyle(
                      fontFamily: HappyBeeTypography.titleFont,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${child.edad} años · ${sessions.length} sesiones registradas',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  sessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Error al cargar el historial: ${snapshot.error}',
                    ),
                  ),
                )
              else if (sessions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.history_toggle_off,
                          size: 48,
                          color: HappyBeeColors.mediumSkyBlue,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Aún no hay sesiones de cepillado registradas para este niño.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...sessions.map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BrushingSessionCard(
                      session: session,
                      storageService: storageService,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
