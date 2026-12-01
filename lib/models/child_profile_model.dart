import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Opción del catálogo cerrado de avatares infantiles HappyBee.
class ChildAvatarOption {
  final String id;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const ChildAvatarOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}

/// Catálogo oficial de avatares para perfiles infantiles (7 a 12 años).
abstract final class ChildAvatarCatalog {
  static const List<ChildAvatarOption> options = [
    ChildAvatarOption(
      id: 'bee_happy',
      label: 'Abejita Feliz',
      icon: Icons.emoji_nature,
      backgroundColor: HappyBeeColors.warmHoneyCream,
      iconColor: HappyBeeColors.logoCharcoal,
    ),
    ChildAvatarOption(
      id: 'bee_explorer',
      label: 'Explorador',
      icon: Icons.explore,
      backgroundColor: HappyBeeColors.pastelBlue,
      iconColor: HappyBeeColors.happyBlue,
    ),
    ChildAvatarOption(
      id: 'bee_star',
      label: 'Estrella',
      icon: Icons.star_rounded,
      backgroundColor: HappyBeeColors.beeYellow,
      iconColor: HappyBeeColors.logoCharcoal,
    ),
    ChildAvatarOption(
      id: 'bee_sunny',
      label: 'Soleado',
      icon: Icons.wb_sunny_rounded,
      backgroundColor: HappyBeeColors.wingLightCyan,
      iconColor: HappyBeeColors.happyBlue,
    ),
    ChildAvatarOption(
      id: 'bee_sport',
      label: 'Deportista',
      icon: Icons.sports_soccer_rounded,
      backgroundColor: HappyBeeColors.lightIceBlue,
      iconColor: HappyBeeColors.logoCharcoal,
    ),
    ChildAvatarOption(
      id: 'bee_reader',
      label: 'Curioso',
      icon: Icons.auto_awesome,
      backgroundColor: HappyBeeColors.wingHighlight,
      iconColor: HappyBeeColors.wingSlateBlue,
    ),
  ];

  static bool isValid(String avatarId) {
    return options.any((item) => item.id == avatarId);
  }

  static ChildAvatarOption byId(String avatarId) {
    return options.firstWhere(
      (item) => item.id == avatarId,
      orElse: () => options.first,
    );
  }
}

/// Modelo de perfil infantil (7 a 12 años) gestionado por el apoderado en `children/{childId}`.
class ChildProfileModel {
  static const int minAge = 7;
  static const int maxAge = 12;
  static const List<String> allowedGenders = ['Masculino', 'Femenino'];

  final String id;
  final String apoderadoUid;
  final String apoderadoEmail;
  final String nombre;
  final String apellido;
  final String fechaNacimiento;
  final int edad;
  final String sexo;
  final String avatar;
  final String createdAt;
  final String updatedAt;

  const ChildProfileModel({
    required this.id,
    required this.apoderadoUid,
    required this.apoderadoEmail,
    required this.nombre,
    required this.apellido,
    required this.fechaNacimiento,
    required this.edad,
    required this.sexo,
    required this.avatar,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calcula la edad cumplida a partir de la fecha de nacimiento.
  static int calculateAge(DateTime birthDate, {DateTime? referenceDate}) {
    final today = referenceDate ?? DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// Verifica el rango etario estricto del MVP (7 a 12 años).
  static bool isValidAge(int age) => age >= minAge && age <= maxAge;

  /// Verifica que el avatar pertenezca al catálogo permitido.
  static bool isValidAvatar(String avatarId) =>
      ChildAvatarCatalog.isValid(avatarId);

  /// Valida todos los campos obligatorios antes de persistir en Firestore.
  static String? validate({
    required String apoderadoUid,
    required String nombre,
    required String apellido,
    required int? edad,
    required String sexo,
    required String avatar,
  }) {
    if (apoderadoUid.trim().isEmpty) {
      return 'Debes iniciar sesión como apoderado.';
    }
    if (nombre.trim().isEmpty || apellido.trim().isEmpty) {
      return 'Nombre y apellido son obligatorios.';
    }
    if (edad == null || !isValidAge(edad)) {
      return 'El niño debe tener entre 7 y 12 años de edad.';
    }
    if (!allowedGenders.contains(sexo)) {
      return 'Selecciona un sexo válido.';
    }
    if (!isValidAvatar(avatar)) {
      return 'Selecciona un avatar infantil válido.';
    }
    return null;
  }

  String get nombreCompleto => '$nombre $apellido'.trim();

  ChildProfileModel copyWith({
    String? id,
    String? apoderadoUid,
    String? apoderadoEmail,
    String? nombre,
    String? apellido,
    String? fechaNacimiento,
    int? edad,
    String? sexo,
    String? avatar,
    String? createdAt,
    String? updatedAt,
  }) {
    return ChildProfileModel(
      id: id ?? this.id,
      apoderadoUid: apoderadoUid ?? this.apoderadoUid,
      apoderadoEmail: apoderadoEmail ?? this.apoderadoEmail,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      edad: edad ?? this.edad,
      sexo: sexo ?? this.sexo,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'apoderadoUid': apoderadoUid,
      'apoderadoEmail': apoderadoEmail,
      'nombre': nombre,
      'apellido': apellido,
      'fechaNacimiento': fechaNacimiento,
      'edad': edad,
      'sexo': sexo,
      'avatar': avatar,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory ChildProfileModel.fromMap(Map<String, dynamic> map, String id) {
    final rawAvatar = (map['avatar'] ?? 'bee_happy') as String;
    final createdAt = (map['createdAt'] ?? '') as String;
    return ChildProfileModel(
      id: id,
      apoderadoUid: (map['apoderadoUid'] ?? '') as String,
      apoderadoEmail: (map['apoderadoEmail'] ?? '') as String,
      nombre: (map['nombre'] ?? '') as String,
      apellido: (map['apellido'] ?? '') as String,
      fechaNacimiento: (map['fechaNacimiento'] ?? '') as String,
      edad: (map['edad'] as num?)?.toInt() ?? 0,
      sexo: (map['sexo'] ?? 'Masculino') as String,
      avatar: isValidAvatar(rawAvatar) ? rawAvatar : 'bee_happy',
      createdAt: createdAt,
      updatedAt: (map['updatedAt'] ?? createdAt) as String,
    );
  }
}
