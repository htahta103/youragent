import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/gemma_provider.dart';
import 'ui/screens/setup_screen.dart';
import 'ui/screens/translator_screen.dart';
import 'ui/theme/app_theme.dart';

class LocalAgentApp extends ConsumerStatefulWidget {
  const LocalAgentApp({super.key});

  @override
  ConsumerState<LocalAgentApp> createState() => _LocalAgentAppState();
}

class _LocalAgentAppState extends ConsumerState<LocalAgentApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(modelNotifierProvider.notifier).checkModelStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final modelState = ref.watch(modelNotifierProvider);

    return MaterialApp(
      title: 'LocalAgent',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: switch (modelState.status) {
        ModelStatus.unknown => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        ModelStatus.ready => const TranslatorScreen(),
        _ => const SetupScreen(),
      },
    );
  }
}
