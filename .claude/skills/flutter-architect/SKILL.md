---
name: flutter-architect
description: Scaffolds and builds Flutter mobile applications with clean architecture. Use when creating Flutter UI components, setting up state management with Riverpod, configuring platform-specific build settings, or structuring the app directory layout. Triggers on "create screen", "add widget", "scaffold", "build UI", "setup riverpod", "add provider", "configure iOS", "configure Android", "pubspec", "flutter create".
---

# Flutter Architecture

## Scaffolding

If the project doesn't exist yet:
```bash
flutter create . --org com.youragent --project-name youragent
```

After scaffolding, enforce this `lib/` structure:
```
lib/
├── main.dart              # App entry point, ProviderScope wrapper
├── app.dart               # MaterialApp/Router configuration
├── ui/                    # Screens and widgets
│   ├── screens/           # Full-page screens
│   ├── widgets/           # Reusable widgets
│   └── theme/             # ThemeData, colors, text styles
├── services/              # Business logic, Gemma integration
├── providers/             # Riverpod providers
└── models/                # Freezed data classes
```

## Riverpod Patterns

### Provider types by use case

| Need | Provider Type |
|------|--------------|
| Computed value | `Provider` |
| Mutable state | `NotifierProvider` |
| Async data fetch | `FutureProvider` / `AsyncNotifierProvider` |
| Stream (token streaming) | `StreamProvider` |
| Scoped per widget | `Provider.family` |

### State management rules

1. Wrap `main()` with `ProviderScope`
2. Use `ConsumerWidget` / `ConsumerStatefulWidget` for widgets reading providers
3. Use `ref.watch()` in build, `ref.read()` in callbacks
4. Keep providers in `lib/providers/`, one file per domain
5. Use `AsyncValue` pattern for loading/error/data states

## UI Patterns

### Chat interface (primary pattern for Gemma apps)

```dart
ListView.builder(
  reverse: true,
  itemCount: messages.length,
  itemBuilder: (context, index) => MessageBubble(
    message: messages[messages.length - 1 - index],
  ),
)
```

- Always use `reverse: true` for chat — auto-scrolls to bottom
- Use `SelectableText` for AI responses (users copy text)
- Show typing indicator while streaming tokens
- Animate token arrival with `AnimatedList` or simple `setState`

### Responsive layout

- Use `LayoutBuilder` or `MediaQuery` for adaptive layouts
- Target minimum 320dp width (small phones)
- Safe area handling: always wrap with `SafeArea`

## Platform Configuration

### Android (`android/app/build.gradle`)
```groovy
android {
    defaultConfig {
        minSdkVersion 24  // Required for MediaPipe
    }
}
```

Add to `AndroidManifest.xml`:
```xml
<uses-feature android:glEsVersion="0x00030001" android:required="false"/>
```

### iOS (`ios/Podfile`)
```ruby
platform :ios, '16.0'
use_frameworks! :linkage => :static
```

Add memory entitlements for large models in `Runner.entitlements`:
```xml
<key>com.apple.developer.kernel.increased-memory-limit</key>
<true/>
```

## Build Verification

After any structural change, run:
```bash
flutter pub get && flutter analyze && dart format lib/ test/
```

## Rules

1. Every screen is a `ConsumerWidget` in `lib/ui/screens/`
2. No business logic in widgets — delegate to providers/services
3. No hardcoded strings — use constants or l10n
4. No `setState` in `ConsumerWidget` — use providers for state
5. Run `flutter pub get` after any `pubspec.yaml` change
