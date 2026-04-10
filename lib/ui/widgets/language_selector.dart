import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/language.dart';
import '../../providers/language_provider.dart';
import '../theme/app_theme.dart';
import 'language_picker_sheet.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langState = ref.watch(languageProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _LanguageButton(
              language: langState.source,
              onTap: () => _showPicker(
                context,
                ref,
                isSource: true,
                current: langState.source,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: IconButton(
              onPressed: langState.source.code == 'auto'
                  ? null
                  : () => ref.read(languageProvider.notifier).swap(),
              icon: Icon(
                Icons.swap_horiz_rounded,
                color: langState.source.code == 'auto'
                    ? AppColors.textHint
                    : AppColors.primary,
              ),
            ),
          ),
          Expanded(
            child: _LanguageButton(
              language: langState.target,
              onTap: () => _showPicker(
                context,
                ref,
                isSource: false,
                current: langState.target,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPicker(
    BuildContext context,
    WidgetRef ref, {
    required bool isSource,
    required Language current,
  }) {
    showModalBottomSheet<Language>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          LanguagePickerSheet(isSource: isSource, selected: current),
    ).then((selected) {
      if (selected != null) {
        if (isSource) {
          ref.read(languageProvider.notifier).setSource(selected);
        } else {
          ref.read(languageProvider.notifier).setTarget(selected);
        }
      }
    });
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.language, required this.onTap});

  final Language language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                language.name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
