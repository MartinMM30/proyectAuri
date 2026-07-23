// lib/auri/voice/stt_engine.dart

import 'dart:async';
import 'dart:io';

import 'package:flutter_sound/flutter_sound.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class STTEngine {
  static final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;

    // Abre el recorder (flutter_sound se encarga del canal nativo)
    await _recorder.openRecorder();

    // Opcional: ajusta la tasa de muestreo, etc.
    await _recorder.setSubscriptionDuration(const Duration(milliseconds: 100));

    _initialized = true;
  }

  /// Graba unos segundos de audio y lo envía al backend Whisper.
  static Future<String> listen() async {
    await _ensureInitialized();

    try {
      // Nombre de archivo en almacenamiento interno
      final fileName =
          'auri_voice_${DateTime.now().millisecondsSinceEpoch}.wav';

      // Empezar a grabar en WAV (16-bit PCM)
      await _recorder.startRecorder(toFile: fileName, codec: Codec.pcm16WAV);

      // ⏱️ Placeholder simple: graba ~6 segundos y detiene
      // Más adelante podemos hacer que la UI controle start/stop
      await Future.delayed(const Duration(seconds: 6));

      final String? path = await _recorder.stopRecorder();
      if (path == null) return "";

      final file = File(path);
      if (!await file.exists()) return "";

      // Manda el archivo al backend Whisper
      final text = await _sendToWhisperBackend(file);
      return text;
    } catch (e) {
      // En caso de fallo, devolvemos cadena vacía
      return "";
    }
  }

  /// Envía el audio al backend Whisper (tu servidor HTTP).
  static Future<String> _sendToWhisperBackend(File audioFile) async {
    final backendUrl = dotenv.env['WHISPER_API_URL'];

    if (backendUrl == null || backendUrl.isEmpty) {
      // Si no hay backend configurado, devolvemos vacío
      return "";
    }

    final uri = Uri.parse('$backendUrl/stt');

    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('audio', audioFile.path))
      ..fields['language'] = 'es';

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      // Backend debe devolver JSON: { "text": "..." }
      try {
        final body = response.body;
        // Muy simple: si sólo devuelves el texto plano,
        // simplemente haz return body;
        // Aquí asumimos JSON {"text":"..."}
        final text = _extractTextFromBody(body);
        return text;
      } catch (_) {
        return "";
      }
    } else {
      return "";
    }
  }

  /// Pequeño helper por si devuelves {"text":"..."} del backend.
  static String _extractTextFromBody(String body) {
    // Si tu backend devuelve texto plano, solo haz:
    // return body;
    //
    // Aquí un parseo muy simple sin depender de dart:convert
    // (puedes cambiarlo a jsonDecode si prefieres):
    if (body.contains('"text"')) {
      final start = body.indexOf('"text"');
      if (start == -1) return "";
      final colon = body.indexOf(':', start);
      if (colon == -1) return "";
      final firstQuote = body.indexOf('"', colon + 1);
      final secondQuote = body.indexOf('"', firstQuote + 1);
      if (firstQuote == -1 || secondQuote == -1) return "";
      return body.substring(firstQuote + 1, secondQuote);
    }
    return body;
  }
}
