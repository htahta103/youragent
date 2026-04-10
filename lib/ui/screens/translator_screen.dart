import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/language_provider.dart';
import '../../providers/translation_provider.dart';
import '../widgets/audio_input_button.dart';
import '../widgets/image_input_button.dart';
import '../widgets/language_selector.dart';
import '../widgets/text_input_bar.dart';
import '../widgets/translation_output.dart';

class TranslatorScreen extends ConsumerWidget {
  const TranslatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translationState = ref.watch(translationProvider);
    final isTranslating = translationState.isTranslating;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Language selector bar
            const LanguageSelector(),

            // Output area
            const Expanded(child: TranslationOutput()),

            // Input area
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Camera + mic row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFE8EAED))),
                  ),
                  child: Row(
                    children: [
                      ImageInputButton(
                        enabled: !isTranslating,
                        onImageSelected: (image) async {
                          final bytes = await image.readAsBytes();
                          final langState = ref.read(languageProvider);
                          ref
                              .read(translationProvider.notifier)
                              .translateImage(
                                imageBytes: bytes,
                                source: langState.source,
                                target: langState.target,
                              );
                        },
                      ),
                      AudioInputButton(
                        enabled: !isTranslating,
                        onAudioRecorded: (path) async {
                          final bytes = await File(path).readAsBytes();
                          final langState = ref.read(languageProvider);
                          ref
                              .read(translationProvider.notifier)
                              .translateAudio(
                                audioBytes: bytes,
                                source: langState.source,
                                target: langState.target,
                              );
                        },
                      ),
                    ],
                  ),
                ),
                // Text input
                TextInputBar(
                  enabled: !isTranslating,
                  onSubmit: (text) {
                    final langState = ref.read(languageProvider);
                    ref
                        .read(translationProvider.notifier)
                        .translateText(
                          text: text,
                          source: langState.source,
                          target: langState.target,
                        );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
