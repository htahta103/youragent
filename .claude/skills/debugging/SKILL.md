---
name: debugging
description: Systematic debugging for Flutter/Dart and Gemma on-device inference issues. Use when diagnosing build failures, runtime crashes, widget rendering bugs, Gemma model loading failures, inference errors, memory issues, or backend compatibility problems. Triggers on "bug", "error", "crash", "fix", "debug", "not working", "fails", "broken", "OOM", "out of memory", "model won't load", "inference failed".
---

# Debugging

Systematic approach: **Reproduce -> Isolate -> Trace -> Fix -> Verify**

## Step 1: Reproduce

Confirm the bug exists and is repeatable.

```bash
# Build diagnostics
flutter doctor -v
flutter analyze
flutter test
```

For runtime bugs: get the exact error message, stack trace, and reproduction steps.

## Step 2: Isolate

Narrow down the source.

### Flutter/Dart Issues

| Symptom | Check |
|---------|-------|
| Build failure | `flutter analyze` output, pubspec version conflicts |
| Widget overflow | `LayoutBuilder` constraints, `Expanded`/`Flexible` usage |
| State not updating | Provider is `ref.watch` not `ref.read` in build |
| Null assertion error | Trace the nullable chain, check `AsyncValue` handling |
| Hot reload broken | Stateful widget key issues, const constructor missing |

### Gemma/Inference Issues

| Symptom | Check |
|---------|-------|
| Model won't load | `isModelInstalled`, file integrity, available memory |
| OOM crash | Model too large for device — try E2B or reduce `maxTokens` |
| Slow inference | Wrong backend (CPU instead of GPU) — check `preferredBackend` |
| Garbled output | Wrong model format, corrupted download — re-download |
| Stream stops mid-response | Token limit hit, memory pressure — reduce context |
| Backend crash | GPU driver issue — fall back to CPU backend |
| Download stalls | Network issue — check retry logic, resume capability |

## Step 3: Trace

Read the relevant code. Follow the data flow:

```
User input -> Provider -> Service -> Gemma model -> Stream -> Provider -> UI
```

For each hop, verify:
- Input is what you expect
- Output is what the next layer expects
- Error handling exists

## Step 4: Fix

Apply the minimal fix. Don't refactor while debugging.

- Fix the bug, not symptoms
- If the fix is in the model layer, don't touch UI
- If the fix requires a workaround, document why with a comment

## Step 5: Verify

```bash
flutter analyze    # No new warnings
flutter test       # All tests pass
```

Test the exact reproduction steps from Step 1. Confirm the bug is gone.

## Common Flutter Fixes

**"RenderFlex overflowed"**: Wrap with `Expanded`, `Flexible`, or `SingleChildScrollView`

**"setState() called after dispose()"**: Cancel async operations in `dispose()`, use `mounted` check

**"Bad state: No element"**: Use `firstOrNull` instead of `first` on possibly-empty iterables

**Riverpod provider not found**: Ensure `ProviderScope` wraps the app in `main()`

## Common Gemma Fixes

**Model takes too long to load**: Pre-load on app start, show loading screen

**Memory warning on iOS**: Release model with `model.close()`, re-load when needed

**NPU not available**: Check device compatibility, fall back gracefully:
```dart
final backend = await _selectBestBackend();
```

**Streaming stops**: Check if `maxTokens` was hit. Increase limit or summarize conversation history.
