import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/gemma_provider.dart';
import '../theme/app_theme.dart';

class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modelState = ref.watch(modelNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 48),
                  // App icon
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.translate_rounded,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // App name
                  Text(
                    'LocalAgent',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Offline AI Translator',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 48),
                  // Status content
                  _buildStatusContent(context, ref, modelState),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusContent(
    BuildContext context,
    WidgetRef ref,
    ModelState modelState,
  ) {
    return switch (modelState.status) {
      ModelStatus.notInstalled => _InitialContent(ref: ref),
      ModelStatus.downloading => _DownloadingContent(
        state: modelState,
        ref: ref,
      ),
      ModelStatus.installed => const _SuccessContent(),
      ModelStatus.loading => const _LoadingContent(),
      ModelStatus.error => _ErrorContent(
        error: modelState.error ?? 'Unknown error',
        ref: ref,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _InitialContent extends StatelessWidget {
  const _InitialContent({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Download the AI model to enable offline translation (~270 MB)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ref.read(modelNotifierProvider.notifier).downloadModel();
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download Model'),
          ),
        ),
      ],
    );
  }
}

class _DownloadingContent extends StatelessWidget {
  const _DownloadingContent({required this.state, required this.ref});

  final ModelState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final percent = state.downloadProgress;
    final downloadedMB = (percent * 270 / 100).toInt();

    return Column(
      children: [
        Text(
          _statusText(percent),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: state.downloadProgress / 100,
            minHeight: 8,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$percent% — $downloadedMB MB / 270 MB',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            ref.read(modelNotifierProvider.notifier).cancelDownload();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  String _statusText(int percent) {
    if (percent < 30) return 'Downloading...';
    if (percent < 70) return 'Keep going...';
    if (percent < 95) return 'Almost done!';
    return 'Finalizing...';
  }
}

class _SuccessContent extends StatelessWidget {
  const _SuccessContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 48,
        ),
        const SizedBox(height: 16),
        Text(
          'Ready!',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Loading AI model...',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        const SizedBox(height: 16),
        Text(
          'Loading AI model...',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({required this.error, required this.ref});

  final String error;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error.length > 150 ? '${error.substring(0, 150)}...' : error,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ref.read(modelNotifierProvider.notifier).downloadModel();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}
