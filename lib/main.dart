import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    initError = e.toString();
  }
  runApp(HappyBeeApp(firebaseInitError: initError));
}

class HappyBeeApp extends StatelessWidget {
  final String? firebaseInitError;

  const HappyBeeApp({super.key, this.firebaseInitError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HappyBee',
      debugShowCheckedModeBanner: false,
      theme: HappyBeeTheme.lightTheme,
      home: firebaseInitError != null
          ? _FirebaseConfigPendingScreen(errorDetail: firebaseInitError!)
          : const AuthGate(),
    );
  }
}

class _FirebaseConfigPendingScreen extends StatelessWidget {
  final String errorDetail;

  const _FirebaseConfigPendingScreen({required this.errorDetail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HappyBee - Configuración')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'Firebase aún no está vinculado',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ejecuta `flutterfire configure --platforms=android` y habilita Auth, Firestore y Storage en Firebase Console.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    errorDetail,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
