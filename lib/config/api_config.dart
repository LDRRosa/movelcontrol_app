import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _urlDefinida = String.fromEnvironment('API_URL');

  static String? _urlPersonalizada;

  static String get urlPadrao {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static String get baseUrl => _urlPersonalizada ?? urlPadrao;

  static bool get usandoUrlPersonalizada => _urlPersonalizada != null;

  static void definirUrl(String? url) {
    final texto = url?.trim() ?? '';
    _urlPersonalizada =
        texto.isEmpty ? null : texto.replaceAll(RegExp(r'/+$'), '');
  }

  static const Duration timeout = Duration(seconds: 10);
}
