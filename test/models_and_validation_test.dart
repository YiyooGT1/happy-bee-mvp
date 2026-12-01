import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session_model.dart';
import 'package:happy_bee/models/child_profile_model.dart';
import 'package:happy_bee/services/auth_service.dart';
import 'package:happy_bee/services/storage_service.dart';

void main() {
  group('ChildProfileModel validations & serialization', () {
    test('calculateAge handles birthday before and after reference date', () {
      final birth = DateTime(2016, 6, 15);
      expect(
        ChildProfileModel.calculateAge(
          birth,
          referenceDate: DateTime(2026, 6, 14),
        ),
        9,
      );
      expect(
        ChildProfileModel.calculateAge(
          birth,
          referenceDate: DateTime(2026, 6, 15),
        ),
        10,
      );
    });

    test('isValidAge enforces 7 to 12 years inclusive', () {
      expect(ChildProfileModel.isValidAge(6), isFalse);
      expect(ChildProfileModel.isValidAge(7), isTrue);
      expect(ChildProfileModel.isValidAge(12), isTrue);
      expect(ChildProfileModel.isValidAge(13), isFalse);
    });

    test('isValidAvatar enforces official catalog', () {
      expect(ChildProfileModel.isValidAvatar('bee_happy'), isTrue);
      expect(ChildProfileModel.isValidAvatar('bee_star'), isTrue);
      expect(ChildProfileModel.isValidAvatar(''), isFalse);
      expect(ChildProfileModel.isValidAvatar('unknown_avatar'), isFalse);
    });

    test('validate returns descriptive errors and null on valid payload', () {
      expect(
        ChildProfileModel.validate(
          apoderadoUid: 'uid-1',
          nombre: 'Sofía',
          apellido: 'Rojas',
          edad: 6,
          sexo: 'Femenino',
          avatar: 'bee_happy',
        ),
        'El niño debe tener entre 7 y 12 años de edad.',
      );

      expect(
        ChildProfileModel.validate(
          apoderadoUid: 'uid-1',
          nombre: 'Sofía',
          apellido: 'Rojas',
          edad: 9,
          sexo: 'Femenino',
          avatar: 'invalid',
        ),
        'Selecciona un avatar infantil válido.',
      );

      expect(
        ChildProfileModel.validate(
          apoderadoUid: 'uid-1',
          nombre: 'Sofía',
          apellido: 'Rojas',
          edad: 9,
          sexo: 'Femenino',
          avatar: 'bee_happy',
        ),
        isNull,
      );
    });

    test('toMap and fromMap preserve all aligned Firestore fields', () {
      const model = ChildProfileModel(
        id: 'child-123',
        apoderadoUid: 'parent-abc',
        apoderadoEmail: 'apoderado@test.cl',
        nombre: 'Mateo',
        apellido: 'Díaz',
        fechaNacimiento: '2017-04-10',
        edad: 9,
        sexo: 'Masculino',
        avatar: 'bee_explorer',
        createdAt: '2026-11-26T20:00:00.000Z',
        updatedAt: '2026-11-26T20:05:00.000Z',
      );

      final restored = ChildProfileModel.fromMap(model.toMap(), 'child-123');
      expect(restored.id, 'child-123');
      expect(restored.apoderadoUid, 'parent-abc');
      expect(restored.apoderadoEmail, 'apoderado@test.cl');
      expect(restored.nombre, 'Mateo');
      expect(restored.apellido, 'Díaz');
      expect(restored.edad, 9);
      expect(restored.avatar, 'bee_explorer');
      expect(restored.createdAt, '2026-11-26T20:00:00.000Z');
      expect(restored.updatedAt, '2026-11-26T20:05:00.000Z');
    });
  });

  group('BrushingSessionModel & StorageService alignment', () {
    test('StorageService builds owner-scoped path matching storage.rules', () {
      final path = StorageService.buildEvidencePath(
        apoderadoUid: 'uid123',
        childId: 'child456',
        sessionId: 'sess789',
      );
      expect(path, 'evidences/uid123/child456/sess789.jpg');
    });

    test('BrushingSessionModel round-trip preserves idempotent session fields', () {
      const session = BrushingSessionModel(
        sessionId: 'sess789',
        apoderadoUid: 'uid123',
        childId: 'child456',
        durationSeconds: 120,
        zonesCompleted: 4,
        evidenceStatus: EvidenceStatus.denied,
        startedAt: '2026-11-26T20:00:00.000Z',
        completedAt: '2026-11-26T20:02:00.000Z',
      );

      final restored = BrushingSessionModel.fromMap(session.toMap(), 'sess789');
      expect(restored.sessionId, 'sess789');
      expect(restored.apoderadoUid, 'uid123');
      expect(restored.childId, 'child456');
      expect(restored.durationSeconds, 120);
      expect(restored.zonesCompleted, 4);
      expect(restored.technique, 'barrido');
      expect(restored.evidenceStatus, EvidenceStatus.denied);
    });
  });

  group('AuthService error translation', () {
    test('translates common FirebaseAuthException codes to Spanish', () {
      expect(
        AuthService.translateAuthException(
          FirebaseAuthException(code: 'invalid-credential'),
        ),
        'Credenciales inválidas. Revisa tu correo y contraseña.',
      );
      expect(
        AuthService.translateAuthException(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        'Este correo electrónico ya se encuentra registrado.',
      );
      expect(
        AuthService.translateAuthException(
          FirebaseAuthException(code: 'weak-password'),
        ),
        'La contraseña es muy débil (mínimo 6 caracteres).',
      );
    });
  });
}
