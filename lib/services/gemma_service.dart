import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_gemma/flutter_gemma.dart';

const _modelUrl =
    'https://huggingface.co/litert-community/gemma-3-270m-it/resolve/main/gemma3-270m-it-q8.task';

/// Must match the exact file name for isModelInstalled() lookup
const _modelFileName = 'gemma3-270m-it-q8.task';

class GemmaService {
  InferenceModel? _model;
  InferenceChat? _chat;
  bool _initialized = false;

  Future<void> initialize({String? huggingFaceToken}) async {
    if (_initialized) return;
    FlutterGemma.initialize(
      huggingFaceToken: huggingFaceToken ?? '',
      maxDownloadRetries: 10,
    );
    _initialized = true;
  }

  Future<bool> isModelInstalled() async {
    return FlutterGemma.isModelInstalled(_modelFileName);
  }

  Future<void> installModel({String? token}) async {
    await FlutterGemma.installModel(
      modelType: ModelType.gemmaIt,
    )
        .fromNetwork(_modelUrl, token: token ?? '')
        .withProgress((progress) {
          _downloadProgressController.add(progress);
        })
        .install();
  }

  final _downloadProgressController = StreamController<int>.broadcast();
  Stream<int> get downloadProgress => _downloadProgressController.stream;

  Future<void> downloadModel({String? token}) async {
    await installModel(token: token);
  }

  Future<void> loadModel() async {
    try {
      _model = await FlutterGemma.getActiveModel(
        maxTokens: 2048,
        preferredBackend: PreferredBackend.gpu,
      );
    } catch (_) {
      _model = await FlutterGemma.getActiveModel(
        maxTokens: 2048,
        preferredBackend: PreferredBackend.cpu,
      );
    }

    _chat = await _model!.createChat(
      temperature: 1.0,
      topK: 64,
      topP: 0.95,
    );
  }

  Stream<String> sendTextMessage(String prompt) async* {
    if (_chat == null) throw StateError('Model not loaded');

    await _chat!.addQuery(Message.text(text: prompt, isUser: true));

    await for (final response in _chat!.generateChatResponseAsync()) {
      if (response is TextResponse) {
        yield response.token;
      }
    }
  }

  Stream<String> sendImageMessage({
    required String prompt,
    required Uint8List imageBytes,
  }) async* {
    if (_chat == null) throw StateError('Model not loaded');

    await _chat!.addQuery(
      Message.withImage(text: prompt, imageBytes: imageBytes, isUser: true),
    );

    await for (final response in _chat!.generateChatResponseAsync()) {
      if (response is TextResponse) {
        yield response.token;
      }
    }
  }

  Stream<String> sendAudioMessage({
    required String prompt,
    required Uint8List audioBytes,
  }) async* {
    if (_chat == null) throw StateError('Model not loaded');

    await _chat!.addQuery(
      Message.withAudio(text: prompt, audioBytes: audioBytes, isUser: true),
    );

    await for (final response in _chat!.generateChatResponseAsync()) {
      if (response is TextResponse) {
        yield response.token;
      }
    }
  }

  Future<void> dispose() async {
    await _model?.close();
    _model = null;
    _chat = null;
  }
}
