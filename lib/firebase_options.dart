// Plantilla limpia para nuevo proyecto Firebase.
// Reemplazar ejecutando: flutterfire configure --platforms=android
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Reemplaza este archivo ejecutando `flutterfire configure --platforms=android`
/// tras crear y habilitar Auth, Firestore y Storage en el nuevo proyecto Firebase.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'HappyBee MVP está orientado exclusivamente a Android.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS - '
          'HappyBee MVP está orientado exclusivamente a Android.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDAJL_gNU9fJBVyGGVq_Lgf_L1INs_8m2Y',
    appId: '1:170317242006:android:9d4ea1e4354ad0761cacb7',
    messagingSenderId: '170317242006',
    projectId: 'happybee-a4ff6',
    storageBucket: 'happybee-a4ff6.firebasestorage.app',
  );
}
