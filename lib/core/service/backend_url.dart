import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

// ==========================================================
// CONFIGURACIÓN
// ==========================================================

/// Nombre MagicDNS del servidor Altea en Tailscale.
///
/// Se usa por defecto cuando no hay `--dart-define=WS_URL=...`
/// ni `--dart-define=API_URL=...`.
const String _tailscaleHost = 'archlinux.tail9963d9.ts.net';

/// Puerto del backend FastAPI.
const int _port = 8000;

/// Path del WebSocket.
const String _wsPath = '/ollama/ws';

// ==========================================================
// API PÚBLICA
// ==========================================================

/// Devuelve la URL del WebSocket.
///
/// Prioridad:
/// 1. `--dart-define=WS_URL=...` (override total).
/// 2. `--dart-define=WS_HOST=...` (override solo del host).
/// 3. Por plataforma.
String defaultWsUrl() {
  const fullOverride = String.fromEnvironment('WS_URL');
  if (fullOverride.isNotEmpty) {
    return fullOverride;
  }

  final host = _resolverHost();

  if (kIsWeb) {
    return 'ws://127.0.0.1:$_port$_wsPath';
  }

  if (Platform.isAndroid) {
    return 'ws://$host:$_port$_wsPath';
  }

  return 'ws://127.0.0.1:$_port$_wsPath';
}

/// Devuelve la URL base del backend HTTP.
///
/// Prioridad:
/// 1. `--dart-define=API_URL=...` (override total).
/// 2. `--dart-define=WS_HOST=...` (override solo del host).
/// 3. Por plataforma.
///
/// Devuelve SIN barra final. Ejemplo:
/// `http://archlinux.tail9963d9.ts.net:8000`
String defaultApiUrl() {
  const fullOverride = String.fromEnvironment('API_URL');
  if (fullOverride.isNotEmpty) {
    return fullOverride;
  }

  final host = _resolverHost();

  if (kIsWeb) {
    return 'http://127.0.0.1:$_port';
  }

  if (Platform.isAndroid) {
    return 'http://$host:$_port';
  }

  return 'http://127.0.0.1:$_port';
}

// ==========================================================
// HELPERS
// ==========================================================

String _resolverHost() {
  const hostOverride = String.fromEnvironment('WS_HOST');
  return hostOverride.isNotEmpty ? hostOverride : _tailscaleHost;
}
