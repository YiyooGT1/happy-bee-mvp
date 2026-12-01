import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService? authService;

  const ProfileScreen({super.key, this.authService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  UserModel? currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = await _authService.getCurrentUserData();
    if (!mounted) return;
    setState(() {
      currentUser = user;
      _isLoading = false;
    });
  }

  bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : currentUser == null
              ? const Center(
                  child: Text('No se pudo cargar el perfil del apoderado.'),
                )
              : Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView(
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: HappyBeeColors.pastelBlue,
                          child: Icon(
                            Icons.person,
                            size: 48,
                            color: HappyBeeColors.happyBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              title: const Text('Nombre completo'),
                              subtitle: Text(
                                '${currentUser!.nombre} ${currentUser!.apellido}',
                              ),
                            ),
                            ListTile(
                              title: const Text('Correo electrónico'),
                              subtitle: Text(currentUser!.email),
                            ),
                            ListTile(
                              title: const Text('Tipo de usuario (Rol)'),
                              subtitle: Text(currentUser!.rol.toUpperCase()),
                            ),
                            if (_hasValue(currentUser!.rut))
                              ListTile(
                                title: const Text('RUT'),
                                subtitle: Text(currentUser!.rut!),
                              ),
                            if (_hasValue(currentUser!.telefono))
                              ListTile(
                                title: const Text('Teléfono'),
                                subtitle: Text(currentUser!.telefono!),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('Cerrar sesión'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade700,
                          side: BorderSide(color: Colors.red.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
