import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:altea/features/loggin/controllers/auth_controller.dart';
import 'package:altea/features/loggin/service/auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthController', () {
    test('estado inicial vacío', () {
      final controller = AuthController(
        service: AuthService(
          client: MockClient((_) async => http.Response('', 200)),
        ),
      );

      expect(controller.logueado, false);
      expect(controller.usuario, isNull);
      expect(controller.token, isNull);
    });

    test('login exitoso guarda estado', () async {
      final client = MockClient((_) async {
        return http.Response(
          '{"access_token":"tok","token_type":"bearer",'
          '"usuario":{"id_usuario":1,"nombre":"Test",'
          '"correo":"test@example.com","fecha_nacimiento":"1995-05-15",'
          '"genero":"Masculino","fecha_registro":"2024-01-01T00:00:00"}}',
          200,
        );
      });

      final controller = AuthController(service: AuthService(client: client));

      final ok = await controller.login(
        correo: 'test@example.com',
        password: 'password123',
      );

      expect(ok, true);
      expect(controller.logueado, true);
      expect(controller.usuario!.nombre, 'Test');
      expect(controller.token, 'tok');
    });

    test('login fallido guarda error', () async {
      final client = MockClient((_) async {
        return http.Response('{"detail":"Credenciales"}', 401);
      });

      final controller = AuthController(service: AuthService(client: client));

      final ok = await controller.login(
        correo: 'test@example.com',
        password: 'mal',
      );

      expect(ok, false);
      expect(controller.logueado, false);
      expect(controller.error, isNotNull);
    });

    test('logout limpia estado', () async {
      final client = MockClient((_) async {
        return http.Response(
          '{"access_token":"tok","token_type":"bearer",'
          '"usuario":{"id_usuario":1,"nombre":"Test",'
          '"correo":"test@example.com","fecha_nacimiento":"1995-05-15",'
          '"genero":"Masculino","fecha_registro":"2024-01-01T00:00:00"}}',
          200,
        );
      });

      final controller = AuthController(service: AuthService(client: client));

      await controller.login(correo: 'test@example.com', password: 'p');
      expect(controller.logueado, true);

      await controller.logout();

      expect(controller.logueado, false);
      expect(controller.usuario, isNull);
      expect(controller.token, isNull);
    });

    test('inicializar sin sesión guardada no hace nada', () async {
      final controller = AuthController(
        service: AuthService(
          client: MockClient((_) async => http.Response('', 200)),
        ),
      );

      await controller.inicializar();

      expect(controller.logueado, false);
    });
  });
  test('edadUsuario es null sin sesión', () {
    final controller = AuthController(
      service: AuthService(
        client: MockClient((_) async => http.Response('', 200)),
      ),
    );

    expect(controller.edadUsuario, isNull);
  });

  test('edadUsuario calcula la edad correctamente', () async {
    // Usuario nacido hace exactamente 30 años.
    final ahora = DateTime.now();
    final cumple = DateTime(ahora.year - 30, ahora.month, ahora.day);

    final client = MockClient((_) async {
      return http.Response(
        '{"access_token":"tok","token_type":"bearer",'
        '"usuario":{"id_usuario":1,"nombre":"Test",'
        '"correo":"test@example.com",'
        '"fecha_nacimiento":"${cumple.year.toString().padLeft(4, "0")}-'
        '${cumple.month.toString().padLeft(2, "0")}-'
        '${cumple.day.toString().padLeft(2, "0")}",'
        '"genero":"Masculino","fecha_registro":"2024-01-01T00:00:00"}}',
        200,
      );
    });

    final controller = AuthController(service: AuthService(client: client));

    await controller.login(correo: 'test@example.com', password: 'p');

    expect(controller.edadUsuario, 30);
  });
}
