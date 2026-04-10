import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/gemma_service.dart';

final gemmaServiceProvider = Provider<GemmaService>((ref) {
  final service = GemmaService();
  ref.onDispose(() => service.dispose());
  return service;
});

enum ModelStatus {
  unknown,
  notInstalled,
  downloading,
  installed,
  loading,
  ready,
  error,
}

class ModelState {
  const ModelState({
    this.status = ModelStatus.unknown,
    this.downloadProgress = 0,
    this.error,
  });

  final ModelStatus status;
  final int downloadProgress;
  final String? error;

  ModelState copyWith({
    ModelStatus? status,
    int? downloadProgress,
    String? error,
  }) {
    return ModelState(
      status: status ?? this.status,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      error: error,
    );
  }
}

class ModelNotifier extends StateNotifier<ModelState> {
  ModelNotifier(this._gemma) : super(const ModelState());

  final GemmaService _gemma;
  StreamSubscription<int>? _downloadSub;

  static const _hfToken = String.fromEnvironment('HUGGINGFACE_TOKEN');

  Future<void> checkModelStatus() async {
    try {
      await _gemma.initialize(huggingFaceToken: _hfToken);
      final installed = await _gemma.isModelInstalled();
      if (installed) {
        state = state.copyWith(status: ModelStatus.installed);
        try {
          await loadModel();
        } catch (_) {
          state = state.copyWith(status: ModelStatus.notInstalled);
        }
      } else {
        state = state.copyWith(status: ModelStatus.notInstalled);
      }
    } catch (e) {
      state = state.copyWith(status: ModelStatus.notInstalled);
    }
  }

  Future<void> downloadModel({String? token}) async {
    state = state.copyWith(
      status: ModelStatus.downloading,
      downloadProgress: 0,
    );

    _downloadSub?.cancel();
    _downloadSub = _gemma.downloadProgress.listen(
      (progress) {
        state = state.copyWith(downloadProgress: progress);
      },
    );

    try {
      await _gemma.downloadModel(token: token ?? _hfToken);
      _downloadSub?.cancel();
      state = state.copyWith(status: ModelStatus.installed);
      await loadModel();
    } catch (e) {
      _downloadSub?.cancel();
      state = state.copyWith(
        status: ModelStatus.error,
        error: 'Download failed: $e',
      );
    }
  }

  void cancelDownload() {
    _downloadSub?.cancel();
    _downloadSub = null;
    state = const ModelState(status: ModelStatus.notInstalled);
  }

  Future<void> loadModel() async {
    state = state.copyWith(status: ModelStatus.loading);
    try {
      await _gemma.loadModel();
      state = state.copyWith(status: ModelStatus.ready);
    } catch (e) {
      state = state.copyWith(
        status: ModelStatus.error,
        error: 'Failed to load model: $e',
      );
    }
  }
}

final modelNotifierProvider = StateNotifierProvider<ModelNotifier, ModelState>((
  ref,
) {
  final gemma = ref.watch(gemmaServiceProvider);
  return ModelNotifier(gemma);
});
