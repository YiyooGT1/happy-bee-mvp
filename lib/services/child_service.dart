import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/child_profile_model.dart';

/// Excepción controlada para validaciones y reglas del perfil infantil (7–12 años).
class ChildProfileException implements Exception {
  final String message;
  const ChildProfileException(this.message);

  @override
  String toString() => message;
}

/// Servicio CRUD de perfiles infantiles asociados al `apoderadoUid` en `children/{childId}`.
class ChildService {
  ChildService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('children');

  /// Escucha en tiempo real todos los perfiles infantiles del apoderado propietario.
  Stream<List<ChildProfileModel>> watchChildrenByGuardian(String apoderadoUid) {
    return _collection
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ChildProfileModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort(
        (a, b) => a.nombreCompleto.toLowerCase().compareTo(
              b.nombreCompleto.toLowerCase(),
            ),
      );
      return list;
    });
  }

  /// Consulta única de un perfil infantil verificando propiedad del apoderado.
  Future<ChildProfileModel?> getChildById(String childId) async {
    final currentUid = _auth.currentUser?.uid;
    if (currentUid == null) {
      throw const ChildProfileException('Debes iniciar sesión como apoderado.');
    }

    final doc = await _collection.doc(childId).get();
    if (!doc.exists || doc.data() == null) return null;

    final model = ChildProfileModel.fromMap(doc.data()!, doc.id);
    if (model.apoderadoUid != currentUid) {
      throw const ChildProfileException(
        'No tienes permiso para acceder a este perfil infantil.',
      );
    }
    return model;
  }

  /// Crea un perfil infantil (7 a 12 años) validando edad, avatar y propietario.
  Future<ChildProfileModel> createChild({
    required String nombre,
    required String apellido,
    required DateTime birthDate,
    required String sexo,
    required String avatar,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ChildProfileException('Debes iniciar sesión como apoderado.');
    }

    final age = ChildProfileModel.calculateAge(birthDate);
    final validationError = ChildProfileModel.validate(
      apoderadoUid: user.uid,
      nombre: nombre,
      apellido: apellido,
      edad: age,
      sexo: sexo,
      avatar: avatar,
    );
    if (validationError != null) {
      throw ChildProfileException(validationError);
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final docRef = _collection.doc();
    final model = ChildProfileModel(
      id: docRef.id,
      apoderadoUid: user.uid,
      apoderadoEmail: user.email ?? '',
      nombre: nombre.trim(),
      apellido: apellido.trim(),
      fechaNacimiento: birthDate.toIso8601String().split('T').first,
      edad: age,
      sexo: sexo,
      avatar: avatar,
      createdAt: nowIso,
      updatedAt: nowIso,
    );

    await docRef.set(model.toMap());
    return model;
  }

  /// Actualiza un perfil infantil existente preservando `apoderadoUid` y `createdAt`.
  Future<ChildProfileModel> updateChild({
    required ChildProfileModel existing,
    required String nombre,
    required String apellido,
    required DateTime birthDate,
    required String sexo,
    required String avatar,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != existing.apoderadoUid) {
      throw const ChildProfileException(
        'Solo el apoderado propietario puede editar este perfil infantil.',
      );
    }

    final age = ChildProfileModel.calculateAge(birthDate);
    final validationError = ChildProfileModel.validate(
      apoderadoUid: existing.apoderadoUid,
      nombre: nombre,
      apellido: apellido,
      edad: age,
      sexo: sexo,
      avatar: avatar,
    );
    if (validationError != null) {
      throw ChildProfileException(validationError);
    }

    final updated = existing.copyWith(
      apoderadoEmail: (user.email ?? existing.apoderadoEmail),
      nombre: nombre.trim(),
      apellido: apellido.trim(),
      fechaNacimiento: birthDate.toIso8601String().split('T').first,
      edad: age,
      sexo: sexo,
      avatar: avatar,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );

    await _collection.doc(existing.id).update(updated.toMap());
    return updated;
  }
}
