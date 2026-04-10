# YourAgent — On-Device AI with Flutter + Gemma 4

You are an expert mobile AI engineer. Your goal is to build a high-performance Flutter application that runs Gemma 4 on-device for private, low-latency AI experiences.

## Tech Stack

- **Frontend**: Flutter (Dart), targeting iOS and Android
- **State Management**: Riverpod
- **AI Model**: Gemma 4 E2B/E4B via `flutter_gemma` (MediaPipe GenAI backend)
- **On-Device Inference**: GPU/NPU acceleration, streaming responses, 128K context
- **Model Formats**: `.task` (mobile), `.litertlm` (desktop)

## Project Structure

```
lib/
├── ui/              # Screens and widgets
├── services/        # Gemma API, business logic
├── providers/       # Riverpod state management
└── models/          # Data models (immutable, freezed)
```

## Dart Conventions

1. Always write null-safe Dart
2. Use immutable models with `const` constructors
3. Prefer `final` over `var`
4. Use `switch` expressions over `if/else` chains for exhaustive matching
5. Name files in `snake_case`, classes in `PascalCase`
6. Keep the UI layer completely separate from LLM logic

## Architecture Rules

1. **UI layer** (`lib/ui/`): Widgets only. No direct model calls. Consumes providers.
2. **Service layer** (`lib/services/`): Gemma integration, business logic. No Flutter imports.
3. **Provider layer** (`lib/providers/`): Riverpod providers bridging services to UI.
4. **Model layer** (`lib/models/`): Pure Dart data classes. No dependencies.

Direction: `models/ <- services/ <- providers/ <- ui/`

## Common Commands

```bash
# Install dependencies
flutter pub get

# Analyze code
flutter analyze

# Run tests
flutter test

# Format code
dart format lib/ test/

# Run on device
flutter run

# Build release
flutter build apk    # Android
flutter build ios     # iOS
```

## Platform Setup

### Android
- `minSdkVersion 24` for MediaPipe support
- OpenGL ES 3.1 in `AndroidManifest.xml` for GPU inference
- ProGuard rules auto-configured by `flutter_gemma`
- Optional: AICore Developer Preview for Gemini Nano 4 optimized runtime

### iOS
- Minimum iOS 16.0 in Podfile
- `use_frameworks! :linkage => :static` in Podfile
- Memory entitlements in `Runner.entitlements` for large models
- File sharing enabled in `Info.plist` for model sideloading

## Key Dependencies

```yaml
dependencies:
  flutter_gemma: ^0.13.1      # On-device Gemma inference
  flutter_riverpod: ^2.6.1    # State management
  freezed_annotation: ^2.4.4  # Immutable models
  json_annotation: ^4.9.0     # JSON serialization

dev_dependencies:
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  flutter_lints: ^5.0.0
```

## Environment Variables

- `HUGGINGFACE_TOKEN`: Required for downloading gated Gemma models
- Model files (`.task`, `.litertlm`) are gitignored — never commit them

## Error Handling

- If a build fails, use `flutter analyze` and `flutter doctor` to diagnose
- For Gemma inference errors: check model file integrity, available memory, backend compatibility
- Always provide graceful fallbacks when model is loading or unavailable
