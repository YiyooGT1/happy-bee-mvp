import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/child_profile_model.dart';
import '../models/user_model.dart';

/// Excepción controlada para errores de dominio en el flujo de autenticación MVP.
class AuthFlowException implements Exception {
  final String message;
  const AuthFlowException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;
  String? get currentEmail => _auth.currentUser?.email;

  /// Traduce códigos de `FirebaseAuthException` a mensajes claros en español.
  static String translateAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Credenciales inválidas. Revisa tu correo y contraseña.';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'email-already-in-use':
        return 'Este correo electrónico ya se encuentra registrado.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'user-disabled':
        return 'Esta cuenta se encuentra deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera unos minutos antes de reintentar.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Verifica tu red e intenta nuevamente.';
      case 'operation-not-allowed':
        return 'El acceso con correo y contraseña no está habilitado en Firebase.';
      default:
        return 'No se pudo completar la autenticación (${e.code}).';
    }
  }

  /// Registro exclusivo de Apoderado para el MVP (`users/{uid}`).
  Future<UserModel> signUpGuardian({
    required String nombre,
    required String apellido,
    required String rut,
    required String telefono,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password.trim(),
    );

    final user = credential.user;
    if (user == null) {
      throw const AuthFlowException(
        'No se obtuvo el usuario autenticado tras el registro.',
      );
    }

    final userModel = UserModel(
      uid: user.uid,
      nombre: nombre.trim(),
      apellido: apellido.trim(),
      email: normalizedEmail,
      rol: 'apoderado',
      rut: rut.trim(),
      telefono: telefono.trim(),
      fechaRegistro: DateTime.now().toUtc().toIso8601String(),
    );

    try {
      await _db.collection('users').doc(user.uid).set(userModel.toUserMap());
      await user.updateDisplayName('${userModel.nombre} ${userModel.apellido}');
    } catch (e) {
      // Evita dejar cuentas huérfanas en Auth si falla el guardado en Firestore.
      try {
        await user.delete();
      } catch (_) {}
      rethrow;
    }

    return userModel;
  }

  /// Método heredado de Entrega 1 preservado para compatibilidad.
  Future<UserCredential?> signUpUser(
    UserModel userModel,
    String password,
  ) async {
    final res = await _auth.createUserWithEmailAndPassword(
      email: userModel.email.trim(),
      password: password.trim(),
    );

    await _db.collection('users').doc(res.user!.uid).set(userModel.toUserMap());
    return res;
  }

  /// Inicio de sesión validando que el usuario corresponda al rol `apoderado`.
  Future<UserModel> signInGuardian({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password.trim(),
    );

    final profile = await getCurrentUserData();
    if (profile == null) {
      await _auth.signOut();
      throw const AuthFlowException(
        'No se encontró el perfil del apoderado en Cloud Firestore.',
      );
    }

    if (profile.rol != 'apoderado') {
      await _auth.signOut();
      throw const AuthFlowException(
        'En este MVP solo está habilitado el acceso para cuentas de Apoderado.',
      );
    }

    return profile;
  }

  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserModel?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  /// Registra un perfil infantil vinculado por `apoderadoUid` (alcance MVP).
  Future<String> registerChildProfile(ChildProfileModel childModel) async {
    final docRef = _db.collection('children').doc();
    await docRef.set(childModel.toMap());
    return docRef.id;
  }

  /// Método heredado de Entrega 1 preservado para compatibilidad.
  Future<void> registerChild(UserModel childModel) async {
    final docRef = _db.collection('children').doc();
    await docRef.set({
      ...childModel.toChildMap(),
      if (currentUid != null) 'apoderadoUid': currentUid,
    });
  }

  Stream<List<ChildProfileModel>> getChildrenByParentUid(String apoderadoUid) {
    return _db
        .collection('children')
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChildProfileModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<UserModel>> getChildrenByParent(String apoderadoEmail) {
    return _db
        .collection('children')
        .where('apoderadoEmail', isEqualTo: apoderadoEmail)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
