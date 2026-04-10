---
name: gemma-integrator
description: Implements on-device AI integration for the Gemma 4 model family in Flutter/Dart via the flutter_gemma package. Use when connecting the app to Gemma, downloading models, implementing streaming inference, setting up multimodal input (text/image/audio), configuring GPU/NPU backends, implementing function calling, building RAG with embeddings, or handling model lifecycle. Triggers on "gemma", "AI integration", "model download", "inference", "streaming", "on-device AI", "NPU", "GPU backend", "embeddings", "RAG", "function calling", "token streaming".
---

# Gemma 4 Integration

## Package Setup

```yaml
dependencies:
  flutter_gemma: ^0.13.1
```

Initialize in `main.dart`:
```dart
await FlutterGemma.initialize(
  huggingFaceToken: const String.fromEnvironment('HUGGINGFACE_TOKEN'),
);
```

Run with token: `flutter run --dart-define=HUGGINGFACE_TOKEN=hf_xxx`

## Model Selection

| Model | Size | Best For |
|-------|------|----------|
| Gemma 4 E2B | ~2.4GB | Speed-first, 3x faster than E4B |
| Gemma 4 E4B | ~4.3GB | Reasoning-first, complex tasks |
| Gemma 3 1B | ~1GB | Ultra-low memory devices |

Default to **E2B** for chat apps. Use **E4B** only when reasoning quality justifies the latency.

## Model Download & Installation

```dart
final installStream = FlutterGemma.installModel(
  modelType: ModelType.gemmaIt,
).fromNetwork(
  'https://huggingface.co/google/gemma-4-e2b/resolve/main/model.task',
  token: huggingFaceToken,
).withProgress((progress) => print('Download: $progress%'));

await installStream.install();
```

- Show download progress in UI (models are 2-4GB)
- Support resume on network interruption (built-in exponential backoff)
- Check `FlutterGemma.isModelInstalled` before inference
- Store in app-private directory (auto-managed)

## Text Generation (Streaming)

```dart
final model = await FlutterGemma.getActiveModel(
  maxTokens: 2048,
  preferredBackend: PreferredBackend.gpu,
);

final chat = await model.createChat();

// Add user message
await chat.addQueryChunk(Message.text(
  text: userInput,
  isUser: true,
));

// Stream response
await for (final chunk in chat.generateChatResponseStream()) {
  yield chunk.text ?? '';
}
```

Always use streaming. Never use single-shot `generateChatResponse()` for user-facing UI.

## Multimodal Input

### Image
```dart
await chat.addQueryChunk(Message.multimodal(
  text: 'Describe this image',
  images: [imageBytes],
  isUser: true,
));
```

### Audio (Android/iOS only, not Web)
```dart
await chat.addQueryChunk(Message.multimodal(
  text: 'Transcribe this audio',
  audio: audioBytes,
  isUser: true,
));
```

## Function Calling

```dart
final tools = [
  Tool(
    name: 'get_weather',
    description: 'Get current weather for a location',
    parameters: {
      'location': ToolParameter(type: 'string', description: 'City name'),
    },
  ),
];

final chat = await model.createChat(
  tools: tools,
  supportsFunctionCalls: true,
);
```

Handle tool calls in the response stream and return results to the chat.

## Backend Selection

```dart
// Prefer NPU > GPU > CPU
final model = await FlutterGemma.getActiveModel(
  preferredBackend: PreferredBackend.gpu, // or .cpu, .npu
);
```

| Backend | When to Use |
|---------|------------|
| NPU | Qualcomm/MediaTek/Tensor devices — fastest, lowest power |
| GPU | Most devices — good balance of speed and compatibility |
| CPU | Fallback only — slow but universal |

Check device capability and fall back gracefully:
```dart
try {
  model = await FlutterGemma.getActiveModel(preferredBackend: PreferredBackend.gpu);
} catch (_) {
  model = await FlutterGemma.getActiveModel(preferredBackend: PreferredBackend.cpu);
}
```

## Embeddings & RAG

```dart
// Generate embeddings
final embedder = await FlutterGemma.getActiveEmbedder();
final embedding = await embedder.generateEmbedding('Query text');

// Store documents
await FlutterGemmaPlugin.instance.addDocumentWithEmbedding(
  id: 'doc_1',
  content: 'Document content',
  embedding: embedding,
);

// Search similar
final results = await FlutterGemmaPlugin.instance.searchSimilar(
  queryEmbedding: queryEmbedding,
  topK: 5,
);
```

Requires EmbeddingGemma model (300M, separate download).

## Error Handling

| Error | Cause | Fix |
|-------|-------|-----|
| Model not found | Not downloaded yet | Check `isModelInstalled`, show download UI |
| Out of memory | Model too large for device | Fall back to smaller model (E2B or 1B) |
| Backend unavailable | GPU/NPU not supported | Fall back to CPU |
| Inference timeout | Context too long or device too slow | Reduce `maxTokens`, truncate history |
| Download failed | Network interruption | Auto-retries with backoff, show retry button |

Always wrap inference in try/catch. Never let a model error crash the app.

## Lifecycle Management

- Call `model.close()` when leaving chat screen
- Don't keep multiple model instances alive
- Monitor memory with `FlutterGemma.getModelMemoryUsage()` if available
- On iOS: handle memory warnings by releasing the model

## Platform-Specific Notes

### Android
- `minSdkVersion 24` for MediaPipe
- OpenGL ES 3.1 for GPU backend
- Large heap in manifest for big models: `android:largeHeap="true"`
- Foreground service auto-starts for downloads >500MB

### iOS
- iOS 16.0 minimum
- Static linking in Podfile
- Increased memory entitlement for models >2GB
- File sharing for model sideloading during development

### Web
- GPU backend only (no CPU)
- Cache API or OPFS for model storage
- CORS required on model hosting server
- Add MediaPipe script tags to `index.html`
