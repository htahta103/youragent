# Product Requirements Document (PRD)

## Gemma Translator — Offline AI Translator App

**Version:** 1.0
**Date:** April 5, 2026
**Author:** Andy
**Status:** Draft

---

## 1. Overview

### 1.1 Product Summary

Gemma Translator is a mobile app that translates text, images, and speech entirely on-device using the Gemma 4 E4B model. No internet connection is required after the initial model download. All processing stays on the user's device, ensuring complete privacy.

### 1.2 Problem Statement

Existing translation apps (Google Translate, DeepL) require an internet connection for high-quality results. Users frequently encounter situations where they need translation but lack connectivity — traveling abroad, visiting restaurants with foreign-language menus, reading printed documents, or communicating in areas with poor reception.

### 1.3 Solution

A lightweight Flutter app powered by Gemma 4 E4B that runs 100% offline after setup. Users can translate via text input, camera (OCR + translate), or voice recording — all processed locally on their device.

### 1.4 Target Users

- International travelers
- Expats and immigrants navigating daily life
- Students learning foreign languages
- Business professionals working with multilingual documents
- Anyone in low-connectivity environments

---

## 2. Goals & Success Metrics

### 2.1 Goals

| Goal | Description |
|------|-------------|
| **Offline-first** | Full functionality with zero internet after model download |
| **Privacy** | No data leaves the device — ever |
| **Simplicity** | One-screen UI, minimal learning curve |
| **Multi-input** | Support text, image, and audio input seamlessly |
| **Speed** | Translation response begins within 2 seconds on modern devices |

### 2.2 Success Metrics

| Metric | Target |
|--------|--------|
| Model download completion rate | > 85% |
| Time to first translation | < 5 seconds (after model loaded) |
| App crash rate | < 1% |
| App size (without model) | < 30 MB |
| Supported languages | 140+ (Gemma 4 native support) |

---

## 3. User Stories

### 3.1 First Launch

> **As a** new user,
> **I want to** download the AI model with a clear progress indicator,
> **So that** I understand what's happening and can use the app afterward.

**Acceptance Criteria:**
- Show model size (~4 GB) and estimated download time
- Display progress bar with percentage
- Allow download to resume if interrupted
- Show clear success message when complete
- Persist model — never re-download unless deleted

### 3.2 Text Translation

> **As a** user,
> **I want to** type or paste text and get an instant translation,
> **So that** I can understand foreign-language content.

**Acceptance Criteria:**
- User selects source and target language
- User types or pastes text into input field
- Translation streams in token-by-token (real-time feel)
- User can copy the result with one tap
- Works completely offline

### 3.3 Image Translation

> **As a** traveler,
> **I want to** take a photo of a menu, sign, or document and get a translation,
> **So that** I can understand printed foreign text around me.

**Acceptance Criteria:**
- User taps camera icon → opens camera or gallery picker
- App sends image to Gemma 4 with OCR + translation prompt
- Result shows: detected text → translated text
- Works with handwritten and printed text
- Supports variable image sizes and orientations

### 3.4 Audio Translation

> **As a** user,
> **I want to** record speech and get a translated transcription,
> **So that** I can understand spoken foreign language.

**Acceptance Criteria:**
- User taps and holds mic button to record
- Audio is sent to Gemma 4 E4B for transcription + translation
- Result shows: transcribed text → translated text
- Maximum recording length: 30 seconds (Gemma 4 limit)
- Works completely offline

### 3.5 Language Selection

> **As a** user,
> **I want to** quickly switch between source and target languages,
> **So that** I can translate in different directions without friction.

**Acceptance Criteria:**
- Dropdown or bottom sheet for language selection
- Swap button to quickly reverse source ↔ target
- Remember last-used language pair
- "Auto-detect" option for source language
- Searchable language list

---

## 4. Feature Specification

### 4.1 Screen Map

```
App Launch
  │
  ├── [Model not installed] → Setup Screen
  │     └── Download progress → Main Screen
  │
  └── [Model installed] → Main Screen
        ├── Language Selector (top)
        ├── Output Area (middle, scrollable)
        └── Input Bar (bottom)
              ├── Text field + send button
              ├── Camera button
              └── Mic button
```

### 4.2 Screen 1 — Setup Screen (first launch only)

| Element | Description |
|---------|-------------|
| App logo + name | Centered branding |
| Model info | "Download AI model to enable offline translation (~4 GB)" |
| Download button | Primary CTA to start download |
| Progress bar | Shows percentage + downloaded/total size |
| Cancel button | Stops download, allows retry |
| Status text | "Downloading...", "Almost done!", "Ready!" |

**Behavior:**
- Check `FlutterGemma.isModelInstalled()` on app start
- If installed → skip to Main Screen
- If not → show Setup Screen
- Download uses `fromNetwork()` with HuggingFace token
- On completion → auto-navigate to Main Screen
- On failure → show retry button with error message

### 4.3 Screen 2 — Main Screen (translator)

#### 4.3.1 Language Selector Bar (top)

| Element | Description |
|---------|-------------|
| Source language dropdown | Default: "Auto-detect" |
| Swap button (↔) | Reverses source and target |
| Target language dropdown | Default: device locale or English |

**Top Languages (shown first):**
English, Vietnamese, Chinese (Simplified), Chinese (Traditional), Japanese, Korean, Thai, French, Spanish, German, Portuguese, Arabic, Hindi, Russian, Indonesian

#### 4.3.2 Output Area (middle)

| Element | Description |
|---------|-------------|
| Original text | Shown in a subtle card (if applicable) |
| Translated text | Shown prominently, streams in real-time |
| Copy button | Copies translation to clipboard |
| Clear button | Resets the output area |
| Loading indicator | Shown while model is generating |

#### 4.3.3 Input Bar (bottom)

| Element | Description |
|---------|-------------|
| Text input field | Expandable, multiline, with send button |
| Camera button (📷) | Opens image picker (camera / gallery) |
| Mic button (🎤) | Hold-to-record audio input |

### 4.4 Prompt Templates

These are the system prompts sent to Gemma 4 for each input mode:

**Text Translation:**
```
You are a translator. Translate the following text from {source_language} to {target_language}.
Output ONLY the translation, no explanations or extra text.

Text: {user_input}
```

**Text Translation (auto-detect source):**
```
You are a translator. Detect the language of the following text, then translate it to {target_language}.
Format your response as:
Detected: {language}
Translation: {translated_text}

Text: {user_input}
```

**Image Translation:**
```
Look at this image. Extract ALL visible text from the image.
Then translate the extracted text from {source_language} to {target_language}.
Format your response as:
Original: {extracted_text}
Translation: {translated_text}
```

**Audio Translation:**
```
Transcribe this audio recording.
Then translate the transcription from {source_language} to {target_language}.
Format your response as:
Transcription: {transcribed_text}
Translation: {translated_text}
```

---

## 5. Technical Architecture

### 5.1 Tech Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter (latest stable) |
| AI Model | Gemma 4 E4B (instruction-tuned, ~4 GB) |
| AI Plugin | `flutter_gemma` ^0.12.2 |
| Image Picker | `image_picker` |
| Markdown Rendering | `flutter_markdown` |
| Local Storage | `shared_preferences` (language prefs) |
| State Management | `setState` or `flutter_bloc` (optional) |

### 5.2 Model Configuration

```dart
// Model installation
await FlutterGemma.installModel(
  modelType: ModelType.gemmaIt,
).fromNetwork(
  modelUrl, // Gemma 4 E4B .task file from HuggingFace
  token: huggingFaceToken,
).withProgress((progress) {
  // update UI
}).install();

// Model creation
final model = await FlutterGemma.getActiveModel(
  maxTokens: 2048,
  preferredBackend: PreferredBackend.gpu,
);

// Chat with image support
final chat = await model.createChat(
  temperature: 0.3,   // low temperature for accurate translation
  topK: 1,
  supportImage: true,
);
```

### 5.3 Platform Setup

**Android (`AndroidManifest.xml`):**
```xml
<uses-native-library android:name="libOpenCL.so" android:required="false"/>
<uses-native-library android:name="libOpenCL-car.so" android:required="false"/>
<uses-native-library android:name="libOpenCL-pixel.so" android:required="false"/>
```

**iOS (`Podfile`):**
```ruby
platform :ios, '16.0'
use_frameworks! :linkage => :static
```

**iOS (`Runner.entitlements`):**
```xml
<key>com.apple.developer.kernel.extended-virtual-addressing</key>
<true/>
<key>com.apple.developer.kernel.increased-memory-limit</key>
<true/>
```

### 5.4 Project Structure

```
lib/
├── main.dart                  # App entry, FlutterGemma init
├── app.dart                   # MaterialApp, routing
├── screens/
│   ├── setup_screen.dart      # Model download UI
│   └── translator_screen.dart # Main translator UI
├── services/
│   ├── gemma_service.dart     # Wrapper around flutter_gemma
│   └── translation_service.dart # Prompt templates + response parsing
├── widgets/
│   ├── language_selector.dart # Source/target language picker
│   ├── translation_output.dart # Result display with copy
│   ├── text_input_bar.dart    # Text input + send
│   ├── audio_input_button.dart # Mic recording button
│   └── image_input_button.dart # Camera/gallery button
├── models/
│   └── language.dart          # Language model (name, code)
└── constants/
    ├── prompts.dart           # Prompt templates
    └── languages.dart         # Supported language list
```

---

## 6. UX / Design Guidelines

### 6.1 Design Principles

- **Minimal**: One screen, no navigation drawer, no tabs
- **Fast**: Streaming output so user sees tokens appearing immediately
- **Clear**: Large readable translated text, small original text
- **Accessible**: High contrast, large tap targets for input buttons

> **Note:** Colors, typography, and theming are left to the design tool (e.g. Stitch). PRD focuses on layout and functionality only.

### 6.2 Layout Sketch

```
┌──────────────────────────────┐
│  🌐 English  ↔  🌐 Vietnamese │  ← language selector
├──────────────────────────────┤
│                              │
│  Original:                   │
│  "Xin chào, bạn khỏe không?"│
│                              │
│  ─────────────────────────── │
│                              │
│  Translation:                │
│  "Hello, how are you?"  📋   │  ← copy button
│                              │
│                              │
│                              │
├──────────────────────────────┤
│  [  Type text here...  ➤ ]  │  ← text input
│  📷          🎤              │  ← camera + mic buttons
└──────────────────────────────┘
```

---

## 7. Device Requirements

### 7.1 Minimum Specs

| Requirement | Value |
|-------------|-------|
| Android | 10+ (API 29) |
| iOS | 16.0+ |
| RAM | 6 GB minimum (8 GB recommended) |
| Storage | 5 GB free space (for model) |
| GPU | Recommended for fast inference |

### 7.2 Performance Targets

| Metric | Target |
|--------|--------|
| Model load time | < 5 seconds |
| Time to first token (text) | < 2 seconds |
| Time to first token (image) | < 4 seconds |
| Time to first token (audio) | < 3 seconds |
| Tokens per second | 15-30 tps (GPU) |

---

## 8. Limitations & Constraints

| Limitation | Detail |
|------------|--------|
| Model size | ~4 GB download required on first launch |
| Audio length | 30 seconds max per recording (Gemma 4 limit) |
| Image quality | OCR accuracy depends on image clarity and resolution |
| Translation quality | Good for common languages, may be weaker for low-resource languages |
| Device heat | Extended use on older devices may cause thermal throttling |
| No conversation memory | Each translation is independent (no multi-turn context) |

---

## 9. Future Enhancements (v2.0)

| Feature | Description |
|---------|-------------|
| Translation history | Save past translations with search |
| Favorite translations | Bookmark frequently used phrases |
| Conversation mode | Two-way real-time translator for face-to-face conversations |
| Offline phrasebook | Pre-built common phrases by category (restaurant, hotel, emergency) |
| Widget | Home screen widget for quick translation |
| Batch image translation | Process multiple photos at once |
| LoRA fine-tuning | Custom fine-tuned model for specific language pairs |
| Share | Share translation via other apps |

---

## 10. Milestones

| Phase | Scope | Duration |
|-------|-------|----------|
| **Phase 1** | Setup screen + text translation | 3-4 days |
| **Phase 2** | Image input (camera/gallery + OCR) | 2-3 days |
| **Phase 3** | Audio input (mic recording) | 2-3 days |
| **Phase 4** | Polish (language selector, copy, UX) | 2-3 days |
| **Phase 5** | Testing on real devices + bug fixes | 2-3 days |
| **Total** | MVP complete | ~2 weeks |

---

## 11. Open Questions

| # | Question | Status |
|---|----------|--------|
| 1 | Exact HuggingFace URL for Gemma 4 E4B `.task` file? | Pending — check `litert-community` repo |
| 2 | Does HuggingFace token need to be embedded or can user provide their own? | TBD |
| 3 | Should we support tablet layout? | TBD |
| 4 | App name — "Gemma Translator"? Or something else? | TBD |
| 5 | Should auto-detect be the default source language? | Recommended yes |

---

*End of PRD*
