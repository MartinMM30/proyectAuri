import 'dart:io';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';

class AudioRecorderService {
  static final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    await _recorder.openRecorder();
    _initialized = true;
  }

  static Future<File> startRecording() async {
    await init();

    final dir = await getTemporaryDirectory();
    final filePath = "${dir.path}/auri_voice.wav";

    await _recorder.startRecorder(toFile: filePath, codec: Codec.pcm16WAV);

    return File(filePath);
  }

  static Future<File?> stopRecording() async {
    final path = await _recorder.stopRecorder();
    if (path == null) return null;
    return File(path);
  }
}
