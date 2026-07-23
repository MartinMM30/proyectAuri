import 'package:flutter/material.dart';
import 'package:auri_app/auri/voice/audio_recorder_service.dart';
import 'package:auri_app/auri/voice/stt_hybrid_engine.dart';
import 'package:auri_app/auri/mind/auri_mind_engine.dart';
import 'package:auri_app/auri/voice/tts_engine.dart';

class VoiceSessionController {
  static Future<void> startVoiceSession() async {
    print("🎤 Auri: Escuchando...");

    // 1. Start recording
    await AudioRecorderService.startRecording();

    // Small delay or UI indicator
    await Future.delayed(const Duration(seconds: 3));

    // 2. Stop recording
    final file = await AudioRecorderService.stopRecording();
    if (file == null) {
      print("❌ No audio file.");
      return;
    }

    // 3. STT → Whisper (backend)
    final text = await STTHybridEngine.transcribe(file);
    print("🗣️ Usuario dijo: $text");

    // 4. Intent Engine
    final reply = await AuriMindEngine.instance.processUserMessage(text);

    print("💜 Respuesta de Auri: ${reply.reply}");

    // 5. TTS speak
    await TTSEngine.speak(reply.reply);
  }
}
