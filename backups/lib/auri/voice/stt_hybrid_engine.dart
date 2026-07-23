import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_sound/flutter_sound.dart';

class STTHybridEngine {
  static const String whisperUrl = "http://10.0.2.2:8000/stt";
  // Si pruebas en teléfono físico usa tu IP local, ej:
  // static const String whisperUrl = "http://192.168.0.12:8000/stt";

  /// Envía el archivo de audio al backend Whisper
  static Future<String> transcribe(File audioFile) async {
    final request = http.MultipartRequest("POST", Uri.parse(whisperUrl));

    request.files.add(
      await http.MultipartFile.fromPath(
        "file",
        audioFile.path,
        filename: "audio.wav",
      ),
    );

    // Puedes enviar `language` si deseas
    request.fields["language"] = "es";

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);

    if (res.statusCode != 200) {
      throw Exception("Error Whisper: ${res.body}");
    }

    final text =
        RegExp(r'"text"\s*:\s*"([^"]+)"').firstMatch(res.body)?.group(1) ?? "";

    return text;
  }
}
