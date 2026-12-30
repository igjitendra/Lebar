import 'package:flutter/services.dart';

/// Opens the phone's built-in speech screen and returns what was said.
class SpeechInputService {
  const SpeechInputService._();

  static const _channel = MethodChannel('lebar_book/speech');

  /// Returns the recognised text, `null` if the user cancelled, or throws
  /// [SpeechUnavailableException] when the phone has no speech recognizer.
  static Future<String?> listen({
    required bool hindi,
    String prompt = '',
  }) async {
    try {
      final text = await _channel.invokeMethod<String>('listen', {
        'locale': hindi ? 'hi-IN' : 'en-IN',
        'prompt': prompt,
      });
      final trimmed = text?.trim() ?? '';
      return trimmed.isEmpty ? null : trimmed;
    } on MissingPluginException {
      throw const SpeechUnavailableException();
    } on PlatformException {
      throw const SpeechUnavailableException();
    }
  }
}

class SpeechUnavailableException implements Exception {
  const SpeechUnavailableException();
}
