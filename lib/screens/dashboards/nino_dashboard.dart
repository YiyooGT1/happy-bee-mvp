import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../welcome_screen.dart';
import '../profile_screen.dart';

class NinoDashboard extends StatefulWidget {
  const NinoDashboard({super.key});

  @override
  State<NinoDashboard> createState() => _NinoDashboardState();
}

class _NinoDashboardState extends State<NinoDashboard> {
  final _authService = AuthService();
  UserModel? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    UserModel? u = await _authService.getCurrentUserData();
    setState(() => currentUser = u);
  }

  void _logout() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
          context, MaterialPageRoute(builder: (_) => const WelcomeScreen()), (r) => false);
    }
  }

  void _showDisabledMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Funcionalidad no disponible en esta entrega.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HappyBee 🐝 - Niño')),
      body: currentUser == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('¡Hola, ${currentUser!.nombre}! 🐝', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    },
                    icon: const Icon(Icons.person),
                    label: const Text('[ Mi perfil ]'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _showDisabledMessage, // 👈 Inhabilitado según la pauta
                    icon: const Icon(Icons.star),
                    label: const Text('[ Actividades ]'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('[ Cerrar sesión ]'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red, padding: const EdgeInsets.all(16)),
                  ),
                ],
              ),
            ),
    );
  }
}