// lib/auri/voice/tts_engine.dart

import 'package:flutter_tts/flutter_tts.dart';

class TTSEngine {
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;

    // Idioma en español
    await _tts.setLanguage("es-ES");
    // Velocidad y tono suaves
    await _tts.setSpeechRate(0.9);
    await _tts.setPitch(1.0);

    // En Android, a veces se requiere este ajuste
    await _tts.awaitSpeakCompletion(true);

    _initialized = true;
  }

  static Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _ensureInitialized();
    await _tts.stop();
    await _tts.speak(text);
  }
}
