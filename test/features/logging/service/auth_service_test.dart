import 'dart:convert';

import 'package:altea/features/loggin/models/usuario.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:altea/features/loggin/service/auth_service.dart';

void main() {
  setUp(() {
    // Mock de SharedPreferences.
    SharedPreferences.setMockInitialValues({});
  });

  // ==========================================================
  // REGISTRO
  // ==========================================================

  group('registrar', () {
    test('200 devuelve AuthResult', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/usuarios/registro');
        return http.Response(
          jsonEncode({
            'access_token': 'token123',
            'token_type': 'bearer',
            'usuario': {
              'id_usuario': 1,
              'nombre': 'Test',
              'correo': 'test@example.com',
              'fecha_nacimiento': '1995-05-15',
              'genero': 'Masculino',
              'fecha_registro': '2024-01-01T00:00:00',
            },
          }),
          201,
        );
      });

      final service = AuthService(client: client);
      final result = await service.registrar(
        nombre: 'Test',
        correo: 'test@example.com',
        password: 'password123',
        fechaNacimiento: DateTime(1995, 5, 15),
        genero: 'Masculino',
      );

      expect(result.token, 'token123');
      expect(result.usuario.nombre, 'Test');
      expect(result.usuario.id, 1);
    });

    test('409 lanza AuthException con código conflict', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'detail': 'Ya existe una cuenta con ese correo.'}),
          409,
        );
      });

      final service = AuthService(client: client);

      expect(
        () => service.registrar(
          nombre: 'Test',
          correo: 'test@example.com',
          password: 'password123',
          fechaNacimiento: DateTime(1995, 5, 15),
          genero: 'Masculino',
        ),
        throwsA(
          isA<AuthException>().having((e) => e.codigo, 'codigo', 'conflict'),
        ),
      );
    });

    test('422 lanza AuthException', () async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'detail': 'Datos inválidos'}), 422);
      });

      final service = AuthService(client: client);

      expect(
        () => service.registrar(
          nombre: '',
          correo: 'mal',
          password: '123',
          fechaNacimiento: DateTime(1995, 5, 15),
          genero: 'Masculino',
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  // ==========================================================
  // LOGIN
  // ==========================================================

  group('login', () {
    test('200 devuelve AuthResult', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/usuarios/login');
        return http.Response(
          jsonEncode({
            'access_token': 'tok',
            'token_type': 'bearer',
            'usuario': {
              'id_usuario': 5,
              'nombre': 'User',
              'correo': 'user@example.com',
              'fecha_nacimiento': '1990-01-01',
              'genero': 'Femenino',
              'fecha_registro': '2024-01-01T00:00:00',
            },
          }),
          200,
        );
      });

      final service = AuthService(client: client);
      final result = await service.login(
        correo: 'user@example.com',
        password: 'password123',
      );

      expect(result.token, 'tok');
      expect(result.usuario.nombre, 'User');
    });

    test('401 lanza AuthException', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'detail': 'Correo o contraseña incorrectos.'}),
          401,
        );
      });

      final service = AuthService(client: client);

      expect(
        () => service.login(correo: 'user@example.com', password: 'mal'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.codigo,
            'codigo',
            'unauthorized',
          ),
        ),
      );
    });
  });

  // ==========================================================
  // ME
  // ==========================================================

  group('me', () {
    test('200 devuelve Usuario', () async {
      final client = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer tok');
        return http.Response(
          jsonEncode({
            'id_usuario': 5,
            'nombre': 'User',
            'correo': 'user@example.com',
            'fecha_nacimiento': '1990-01-01',
            'genero': 'Femenino',
            'fecha_registro': '2024-01-01T00:00:00',
          }),
          200,
        );
      });

      final service = AuthService(client: client);
      final usuario = await service.me('tok');

      expect(usuario.nombre, 'User');
    });

    test('401 lanza AuthException', () async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'detail': 'Token inválido'}), 401);
      });

      final service = AuthService(client: client);

      expect(
        () => service.me('tok-invalido'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.codigo,
            'codigo',
            'unauthorized',
          ),
        ),
      );
    });
  });

  // ==========================================================
  // STORAGE
  // ==========================================================

  group('storage', () {
    test('guardarSesion y cargarSesion funcionan', () async {
      final client = MockClient((_) async => http.Response('', 200));
      final service = AuthService(client: client);

      final usuario = Usuario(
        id: 1,
        nombre: 'Test',
        correo: 'test@example.com',
        fechaNacimiento: DateTime(1995, 5, 15),
        genero: 'Masculino',
        fechaRegistro: DateTime(2024, 1, 1),
      );

      await service.guardarSesion(AuthResult(token: 'abc', usuario: usuario));

      final cargada = await service.cargarSesion();

      expect(cargada, isNotNull);
      expect(cargada!.token, 'abc');
      expect(cargada.usuario.id, 1);
    });

    test('cargarSesion sin datos devuelve null', () async {
      final client = MockClient((_) async => http.Response('', 200));
      final service = AuthService(client: client);

      final cargada = await service.cargarSesion();

      expect(cargada, isNull);
    });

    test('borrarSesion elimina los datos', () async {
      final client = MockClient((_) async => http.Response('', 200));
      final service = AuthService(client: client);

      final usuario = Usuario(
        id: 1,
        nombre: 'Test',
        correo: 'test@example.com',
        fechaNacimiento: DateTime(1995, 5, 15),
        genero: 'Masculino',
        fechaRegistro: DateTime(2024, 1, 1),
      );

      await service.guardarSesion(AuthResult(token: 'abc', usuario: usuario));
      await service.borrarSesion();

      final cargada = await service.cargarSesion();
      expect(cargada, isNull);
    });
  });
}
