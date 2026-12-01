import 'package:flutter/material.dart';
import '../../models/brushing_session_model.dart';
import '../../models/child_profile_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/brushing_session_service.dart';
import '../../services/child_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/brushing_session_card.dart';
import '../../widgets/child_avatar_widget.dart';
import '../brushing_history_screen.dart';
import '../brushing_session_screen.dart';
import '../child_profile_form_screen.dart';
import '../profile_screen.dart';
import '../welcome_screen.dart';

class ApoderadoDashboard extends StatefulWidget {
  final UserModel? initialUser;
  final AuthService? authService;
  final ChildService? childService;
  final BrushingSessionRepository? sessionRepository;
  final StorageService? storageService;

  const ApoderadoDashboard({
    super.key,
    this.initialUser,
    this.authService,
    this.childService,
    this.sessionRepository,
    this.storageService,
  });

  @override
  State<ApoderadoDashboard> createState() => _ApoderadoDashboardState();
}

class _ApoderadoDashboardState extends State<ApoderadoDashboard> {
  late final AuthService _authService = widget.authService ?? AuthService();
  late final ChildService _childService = widget.childService ?? ChildService();
  late final BrushingSessionRepository _sessionRepository =
      widget.sessionRepository ?? BrushingSessionService();

  UserModel? currentUser;
  String? _selectedChildId;

  @override
  void initState() {
    super.initState();
    currentUser = widget.initialUser;
    if (currentUser == null) {
      _loadUser();
    }
  }

  Future<void> _loadUser() async {
    final user = await _authService.getCurrentUserData();
    if (!mounted) return;
    setState(() => currentUser = user);
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (r) => false,
    );
  }

  Future<void> _openChildForm({ChildProfileModel? existing}) async {
    final saved = await Navigator.push<ChildProfileModel>(
      context,
      MaterialPageRoute(
        builder: (_) => ChildProfileFormScreen(
          existingChild: existing,
          childService: _childService,
        ),
      ),
    );
    if (saved != null && mounted) {
      setState(() => _selectedChildId = saved.id);
    }
  }

  void _openBrushingSession(ChildProfileModel child, String apoderadoUid) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrushingSessionScreen(
          child: child,
          apoderadoUid: apoderadoUid,
          repository: _sessionRepository,
        ),
      ),
    );
  }

  void _openBrushingHistory(ChildProfileModel child, String apoderadoUid) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrushingHistoryScreen(
          child: child,
          apoderadoUid: apoderadoUid,
          repository: _sessionRepository,
          storageService: widget.storageService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HappyBee - Apoderado'),
        actions: [
          IconButton(
            tooltip: 'Mi perfil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(authService: _authService),
                ),
              );
            },
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<ChildProfileModel>>(
              stream: _childService.watchChildrenByGuardian(user.uid),
              builder: (context, snapshot) {
                final children = snapshot.data ?? const <ChildProfileModel>[];
                ChildProfileModel? selectedChild;
                if (children.isNotEmpty) {
                  selectedChild = children.firstWhere(
                    (c) => c.id == _selectedChildId,
                    orElse: () => children.first,
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(20.0),
                  children: [
                    Card(
                      color: HappyBeeColors.warmHoneyCream,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, ${user.nombre}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Administra los perfiles infantiles (7 a 12 años) y acompaña su rutina de cepillado.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Perfiles infantiles',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        TextButton.icon(
                          onPressed: () => _openChildForm(),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Agregar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        children.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snapshot.hasError)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'No se pudieron cargar los perfiles infantiles: ${snapshot.error}',
                          ),
                        ),
                      )
                    else if (children.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.child_care,
                                size: 48,
                                color: HappyBeeColors.mediumSkyBlue,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Aún no registras un perfil infantil (7 a 12 años).',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: () => _openChildForm(),
                                icon: const Icon(Icons.person_add_alt_1),
                                label: const Text('Crear primer perfil infantil'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      ...children.map((child) {
                        final isSelected = selectedChild?.id == child.id;
                        return Card(
                          color: isSelected
                              ? HappyBeeColors.lightIceBlue
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: isSelected
                                  ? HappyBeeColors.happyBlue
                                  : HappyBeeColors.pastelBlue,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            onTap: () =>
                                setState(() => _selectedChildId = child.id),
                            leading: ChildAvatarWidget(
                              avatarId: child.avatar,
                              isSelected: isSelected,
                            ),
                            title: Text(
                              child.nombreCompleto,
                              style: const TextStyle(
                                fontFamily: HappyBeeTypography.titleFont,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${child.edad} años · ${child.sexo}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Editar perfil infantil',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: HappyBeeColors.happyBlue,
                              ),
                              onPressed: () => _openChildForm(existing: child),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      if (selectedChild != null)
                        _SelectedChildTrackingSection(
                          child: selectedChild,
                          apoderadoUid: user.uid,
                          sessionRepository: _sessionRepository,
                          storageService: widget.storageService,
                          onStartBrushing: () =>
                              _openBrushingSession(selectedChild!, user.uid),
                          onOpenHistory: () =>
                              _openBrushingHistory(selectedChild!, user.uid),
                        ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

class _SelectedChildTrackingSection extends StatelessWidget {
  final ChildProfileModel child;
  final String apoderadoUid;
  final BrushingSessionRepository sessionRepository;
  final StorageService? storageService;
  final VoidCallback onStartBrushing;
  final VoidCallback onOpenHistory;

  const _SelectedChildTrackingSection({
    required this.child,
    required this.apoderadoUid,
    required this.sessionRepository,
    this.storageService,
    required this.onStartBrushing,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BrushingSessionModel>>(
      stream: sessionRepository.watchSessionsByChild(
        apoderadoUid: apoderadoUid,
        childId: child.id,
      ),
      builder: (context, snapshot) {
        final sessions = snapshot.data ?? const <BrushingSessionModel>[];
        final completedCount = sessions
            .where((s) => s.sessionStatus == BrushingCompletionStatus.completed)
            .length;
        final capturedCount = sessions
            .where((s) => s.evidenceStatus == EvidenceStatus.captured)
            .length;
        final lastSessionText = sessions.isEmpty
            ? 'Sin sesiones aún'
            : HappyBeeFormatters.formatIsoDateTime(sessions.first.completedAt);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: HappyBeeColors.pastelBlue,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seguimiento de ${child.nombre} (${child.edad} años)',
                      style: const TextStyle(
                        fontFamily: HappyBeeTypography.titleFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: HappyBeeColors.logoCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _MetricChip(
                          label: 'Sesiones',
                          value: '${sessions.length}',
                        ),
                        const SizedBox(width: 8),
                        _MetricChip(
                          label: 'Completadas',
                          value: '$completedCount',
                        ),
                        const SizedBox(width: 8),
                        _MetricChip(
                          label: 'Con foto',
                          value: '$capturedCount',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Último cepillado: $lastSessionText',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onStartBrushing,
              icon: const Icon(Icons.timer_outlined),
              label: const Text('Iniciar cepillado guiado (~2 min)'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onOpenHistory,
              icon: const Icon(Icons.history),
              label: const Text('Ver historial completo'),
            ),
            if (sessions.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Sesiones recientes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...sessions.take(3).map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BrushingSessionCard(
                        session: session,
                        storageService: storageService,
                      ),
                    ),
                  ),
            ],
          ],
        );
      },
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetricChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: HappyBeeTypography.titleFont,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: HappyBeeColors.happyBlue,
              ),
            ),
            Text(label, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
