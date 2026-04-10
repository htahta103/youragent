import 'dart:typed_data';

import '../constants/prompts.dart';
import '../models/language.dart';
import '../models/translation_result.dart';
import 'gemma_service.dart';

class TranslationService {
  TranslationService(this._gemma);

  final GemmaService _gemma;

  Stream<TranslationResult> translateText({
    required String text,
    required Language source,
    required Language target,
  }) async* {
    final prompt = source.code == 'auto'
        ? autoDetectTranslationPrompt(targetLanguage: target.name, text: text)
        : textTranslationPrompt(
            sourceLanguage: source.name,
            targetLanguage: target.name,
            text: text,
          );

    final buffer = StringBuffer();

    await for (final token in _gemma.sendTextMessage(prompt)) {
      buffer.write(token);
      final parsed = _parseResponse(
        buffer.toString(),
        inputType: TranslationInputType.text,
        isAutoDetect: source.code == 'auto',
      );
      yield parsed.copyWith(isStreaming: true);
    }

    yield _parseResponse(
      buffer.toString(),
      inputType: TranslationInputType.text,
      isAutoDetect: source.code == 'auto',
    );
  }

  Stream<TranslationResult> translateImage({
    required Uint8List imageBytes,
    required Language source,
    required Language target,
  }) async* {
    final prompt = imageTranslationPrompt(
      sourceLanguage: source.code == 'auto' ? 'Auto-detect' : source.name,
      targetLanguage: target.name,
    );

    final buffer = StringBuffer();

    await for (final token in _gemma.sendImageMessage(
      prompt: prompt,
      imageBytes: imageBytes,
    )) {
      buffer.write(token);
      final parsed = _parseResponse(
        buffer.toString(),
        inputType: TranslationInputType.image,
        isAutoDetect: true,
      );
      yield parsed.copyWith(isStreaming: true);
    }

    yield _parseResponse(
      buffer.toString(),
      inputType: TranslationInputType.image,
      isAutoDetect: true,
    );
  }

  Stream<TranslationResult> translateAudio({
    required Uint8List audioBytes,
    required Language source,
    required Language target,
  }) async* {
    final prompt = audioTranslationPrompt(
      sourceLanguage: source.code == 'auto' ? 'Auto-detect' : source.name,
      targetLanguage: target.name,
    );

    final buffer = StringBuffer();

    await for (final token in _gemma.sendAudioMessage(
      prompt: prompt,
      audioBytes: audioBytes,
    )) {
      buffer.write(token);
      final parsed = _parseResponse(
        buffer.toString(),
        inputType: TranslationInputType.audio,
        isAutoDetect: true,
      );
      yield parsed.copyWith(isStreaming: true);
    }

    yield _parseResponse(
      buffer.toString(),
      inputType: TranslationInputType.audio,
      isAutoDetect: true,
    );
  }

  TranslationResult _parseResponse(
    String raw, {
    required TranslationInputType inputType,
    required bool isAutoDetect,
  }) {
    String? originalText;
    String? detectedLanguage;
    String translatedText = raw.trim();

    if (isAutoDetect && inputType == TranslationInputType.text) {
      final detectedMatch = RegExp(
        r'Detected:\s*(.+)',
        caseSensitive: false,
      ).firstMatch(raw);
      final translationMatch = RegExp(
        r'Translation:\s*(.+)',
        caseSensitive: false,
      ).firstMatch(raw);

      if (detectedMatch != null) {
        detectedLanguage = detectedMatch.group(1)?.trim();
      }
      if (translationMatch != null) {
        translatedText = translationMatch.group(1)?.trim() ?? raw.trim();
      }
    } else if (inputType == TranslationInputType.image) {
      final originalMatch = RegExp(
        r'Original:\s*(.+?)(?=Translation:)',
        dotAll: true,
      ).firstMatch(raw);
      final translationMatch = RegExp(
        r'Translation:\s*(.+)',
        dotAll: true,
      ).firstMatch(raw);

      if (originalMatch != null) {
        originalText = originalMatch.group(1)?.trim();
      }
      if (translationMatch != null) {
        translatedText = translationMatch.group(1)?.trim() ?? raw.trim();
      }
    } else if (inputType == TranslationInputType.audio) {
      final transcriptionMatch = RegExp(
        r'Transcription:\s*(.+?)(?=Translation:)',
        dotAll: true,
      ).firstMatch(raw);
      final translationMatch = RegExp(
        r'Translation:\s*(.+)',
        dotAll: true,
      ).firstMatch(raw);

      if (transcriptionMatch != null) {
        originalText = transcriptionMatch.group(1)?.trim();
      }
      if (translationMatch != null) {
        translatedText = translationMatch.group(1)?.trim() ?? raw.trim();
      }
    }

    return TranslationResult(
      inputType: inputType,
      originalText: originalText,
      detectedLanguage: detectedLanguage,
      translatedText: translatedText,
    );
  }
}
