class UserModel {
  final String uid;
  final String nombre;
  final String apellido;
  final String email;
  final String rol;

  final String? rut;
  final String? telefono;

  final String? especialidad;
  final String? numeroRegistroProfesional;

  final String? fechaNacimiento;
  final int? edad;
  final String? sexo;
  final String? apoderadoEmail;
  final String? fechaRegistro;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.rol,
    this.rut,
    this.telefono,
    this.especialidad,
    this.numeroRegistroProfesional,
    this.fechaNacimiento,
    this.edad,
    this.sexo,
    this.apoderadoEmail,
    this.fechaRegistro,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'rol': rol,
      'rut': rut,
      'telefono': telefono,
      'especialidad': especialidad,
      'numeroRegistroProfesional': numeroRegistroProfesional,
      'fechaNacimiento': fechaNacimiento,
      'edad': edad,
      'sexo': sexo,
      'apoderadoEmail': apoderadoEmail,
      'fechaRegistro': fechaRegistro ?? DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Mapa alineado con `users/{uid}` en `docs/database-model.md` y `firestore.rules`.
  Map<String, dynamic> toUserMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono ?? '',
      'rol': rol,
      'rut': rut ?? '',
      if (rol == 'dentista' && especialidad != null)
        'especialidad': especialidad,
      if (rol == 'dentista' && numeroRegistroProfesional != null)
        'numeroRegistroProfesional': numeroRegistroProfesional,
      'fechaRegistro': fechaRegistro ?? DateTime.now().toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toChildMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'fechaNacimiento': fechaNacimiento ?? '',
      'edad': edad ?? 0,
      'sexo': sexo ?? '',
      'apoderadoEmail': apoderadoEmail ?? '',
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      nombre: (map['nombre'] ?? '') as String,
      apellido: (map['apellido'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      rol: (map['rol'] ?? 'apoderado') as String,
      rut: map['rut'] as String?,
      telefono: map['telefono'] as String?,
      especialidad: map['especialidad'] as String?,
      numeroRegistroProfesional: map['numeroRegistroProfesional'] as String?,
      fechaNacimiento: map['fechaNacimiento'] as String?,
      edad: (map['edad'] as num?)?.toInt(),
      sexo: map['sexo'] as String?,
      apoderadoEmail: map['apoderadoEmail'] as String?,
      fechaRegistro: map['fechaRegistro'] as String?,
    );
  }
}
