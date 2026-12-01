import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'dashboards/apoderado_dashboard.dart';
import 'welcome_screen.dart';

/// Controla la persistencia de sesión del apoderado al iniciar la aplicación (`Spec 001`).
class AuthGate extends StatefulWidget {
  final AuthService? authService;

  const AuthGate({super.key, this.authService});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _authService = widget.authService ?? AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final firebaseUser = authSnapshot.data;
        if (firebaseUser == null) {
          return const WelcomeScreen();
        }

        return FutureBuilder<UserModel?>(
          future: _authService.getCurrentUserData(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = profileSnapshot.data;
            if (profile != null && profile.rol == 'apoderado') {
              return ApoderadoDashboard(initialUser: profile);
            }

            return _InvalidSessionScreen(
              onReturnToWelcome: () async {
                await _authService.signOut();
              },
            );
          },
        );
      },
    );
  }
}

class _InvalidSessionScreen extends StatelessWidget {
  final Future<void> Function() onReturnToWelcome;

  const _InvalidSessionScreen({required this.onReturnToWelcome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Tu cuenta no corresponde a un Apoderado válido para este MVP.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: onReturnToWelcome,
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
