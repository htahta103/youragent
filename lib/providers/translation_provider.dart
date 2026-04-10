import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/language.dart';
import '../models/translation_result.dart';
import '../services/translation_service.dart';
import 'gemma_provider.dart';

final translationServiceProvider = Provider<TranslationService>((ref) {
  final gemma = ref.watch(gemmaServiceProvider);
  return TranslationService(gemma);
});

class TranslationState {
  const TranslationState({this.result, this.isTranslating = false, this.error});

  final TranslationResult? result;
  final bool isTranslating;
  final String? error;

  TranslationState copyWith({
    TranslationResult? result,
    bool? isTranslating,
    String? error,
  }) {
    return TranslationState(
      result: result ?? this.result,
      isTranslating: isTranslating ?? this.isTranslating,
      error: error,
    );
  }
}

class TranslationNotifier extends StateNotifier<TranslationState> {
  TranslationNotifier(this._service) : super(const TranslationState());

  final TranslationService _service;

  Future<void> translateText({
    required String text,
    required Language source,
    required Language target,
  }) async {
    state = const TranslationState(isTranslating: true);

    try {
      await for (final result in _service.translateText(
        text: text,
        source: source,
        target: target,
      )) {
        state = state.copyWith(result: result);
      }
      state = state.copyWith(isTranslating: false);
    } catch (e) {
      state = TranslationState(error: 'Translation failed: $e');
    }
  }

  Future<void> translateImage({
    required Uint8List imageBytes,
    required Language source,
    required Language target,
  }) async {
    state = const TranslationState(isTranslating: true);

    try {
      await for (final result in _service.translateImage(
        imageBytes: imageBytes,
        source: source,
        target: target,
      )) {
        state = state.copyWith(result: result);
      }
      state = state.copyWith(isTranslating: false);
    } catch (e) {
      state = TranslationState(error: 'Image translation failed: $e');
    }
  }

  Future<void> translateAudio({
    required Uint8List audioBytes,
    required Language source,
    required Language target,
  }) async {
    state = const TranslationState(isTranslating: true);

    try {
      await for (final result in _service.translateAudio(
        audioBytes: audioBytes,
        source: source,
        target: target,
      )) {
        state = state.copyWith(result: result);
      }
      state = state.copyWith(isTranslating: false);
    } catch (e) {
      state = TranslationState(error: 'Audio translation failed: $e');
    }
  }

  void clear() {
    state = const TranslationState();
  }
}

final translationProvider =
    StateNotifierProvider<TranslationNotifier, TranslationState>((ref) {
      final service = ref.watch(translationServiceProvider);
      return TranslationNotifier(service);
    });
