import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/languages.dart';
import '../models/language.dart';

class LanguageState {
  const LanguageState({required this.source, required this.target});

  final Language source;
  final Language target;
}

Language _defaultTargetLanguage() {
  final locale = ui.PlatformDispatcher.instance.locale;
  final code = locale.languageCode;
  final match = allLanguages.where((l) => l.code == code).firstOrNull;
  return match ?? const Language(code: 'en', name: 'English');
}

class LanguageNotifier extends StateNotifier<LanguageState> {
  LanguageNotifier()
    : super(
        LanguageState(source: autoDetect, target: _defaultTargetLanguage()),
      ) {
    _loadSavedLanguages();
  }

  Future<void> _loadSavedLanguages() async {
    final prefs = await SharedPreferences.getInstance();
    final sourceCode = prefs.getString('source_language');
    final targetCode = prefs.getString('target_language');

    Language? source;
    Language? target;

    if (sourceCode != null) {
      if (sourceCode == 'auto') {
        source = autoDetect;
      } else {
        source = allLanguages.where((l) => l.code == sourceCode).firstOrNull;
      }
    }

    if (targetCode != null) {
      target = allLanguages.where((l) => l.code == targetCode).firstOrNull;
    }

    state = LanguageState(
      source: source ?? state.source,
      target: target ?? state.target,
    );
  }

  Future<void> setSource(Language language) async {
    state = LanguageState(source: language, target: state.target);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('source_language', language.code);
  }

  Future<void> setTarget(Language language) async {
    state = LanguageState(source: state.source, target: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('target_language', language.code);
  }

  Future<void> swap() async {
    if (state.source.code == 'auto') return;
    final newSource = state.target;
    final newTarget = state.source;
    state = LanguageState(source: newSource, target: newTarget);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('source_language', newSource.code);
    await prefs.setString('target_language', newTarget.code);
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>(
  (ref) {
    return LanguageNotifier();
  },
);
