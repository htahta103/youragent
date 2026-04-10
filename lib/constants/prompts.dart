String textTranslationPrompt({
  required String sourceLanguage,
  required String targetLanguage,
  required String text,
}) {
  return 'You are a translator. Translate the following text from '
      '$sourceLanguage to $targetLanguage.\n'
      'Output ONLY the translation, no explanations or extra text.\n\n'
      'Text: $text';
}

String autoDetectTranslationPrompt({
  required String targetLanguage,
  required String text,
}) {
  return 'You are a translator. Detect the language of the following text, '
      'then translate it to $targetLanguage.\n'
      'Format your response as:\n'
      'Detected: {language}\n'
      'Translation: {translated_text}\n\n'
      'Text: $text';
}

String imageTranslationPrompt({
  required String sourceLanguage,
  required String targetLanguage,
}) {
  final source = sourceLanguage == 'Auto-detect'
      ? 'the detected language'
      : sourceLanguage;
  return 'Look at this image. Extract ALL visible text from the image.\n'
      'Then translate the extracted text from $source to $targetLanguage.\n'
      'Format your response as:\n'
      'Original: {extracted_text}\n'
      'Translation: {translated_text}';
}

String audioTranslationPrompt({
  required String sourceLanguage,
  required String targetLanguage,
}) {
  final source = sourceLanguage == 'Auto-detect'
      ? 'the detected language'
      : sourceLanguage;
  return 'Transcribe this audio recording.\n'
      'Then translate the transcription from $source to $targetLanguage.\n'
      'Format your response as:\n'
      'Transcription: {transcribed_text}\n'
      'Translation: {translated_text}';
}
