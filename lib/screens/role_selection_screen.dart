import 'package:flutter/material.dart';
import 'register_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _selectRole(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterScreen(selectedRole: role)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¿Qué tipo de usuario eres?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => _selectRole(context, 'apoderado'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(18)),
              child: const Text('[ Apoderado ]', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _selectRole(context, 'nino'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(18)),
              child: const Text('[ Niño / Alumno ]', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _selectRole(context, 'dentista'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(18)),
              child: const Text('[ Dentista ]', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}