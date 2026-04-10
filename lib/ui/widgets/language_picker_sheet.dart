import 'package:flutter/material.dart';

import '../../constants/languages.dart';
import '../../models/language.dart';
import '../theme/app_theme.dart';

class LanguagePickerSheet extends StatefulWidget {
  const LanguagePickerSheet({
    super.key,
    required this.isSource,
    required this.selected,
  });

  final bool isSource;
  final Language selected;

  @override
  State<LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<LanguagePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Language> get _filteredLanguages {
    final source = allLanguages;
    if (_query.isEmpty) return source;
    final lower = _query.toLowerCase();
    return source
        .where(
          (l) =>
              l.name.toLowerCase().contains(lower) ||
              (l.nativeName?.toLowerCase().contains(lower) ?? false) ||
              l.code.toLowerCase().contains(lower),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLanguages;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          // Handle
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            widget.isSource ? 'Source Language' : 'Target Language',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search languages...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear, size: 18),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: _buildItems(filtered).length,
              itemBuilder: (context, index) {
                final item = _buildItems(filtered)[index];
                return item;
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildItems(List<Language> filtered) {
    final items = <Widget>[];

    // Auto-detect option for source
    if (widget.isSource && _query.isEmpty) {
      items.add(
        _LanguageTile(
          language: autoDetect,
          isSelected: widget.selected.code == 'auto',
          onTap: () => Navigator.pop(context, autoDetect),
        ),
      );
      items.add(const Divider(height: 1, indent: 16, endIndent: 16));
    }

    // Top languages section
    if (_query.isEmpty) {
      items.add(const _SectionHeader(title: 'Popular'));
      for (final lang in topLanguages) {
        if (!widget.isSource && lang.code == 'auto') continue;
        items.add(
          _LanguageTile(
            language: lang,
            isSelected: widget.selected.code == lang.code,
            onTap: () => Navigator.pop(context, lang),
          ),
        );
      }
      items.add(const Divider(height: 1, indent: 16, endIndent: 16));
      items.add(const _SectionHeader(title: 'All Languages'));
    }

    // All / filtered languages
    for (final lang in filtered) {
      if (!widget.isSource && lang.code == 'auto') continue;
      items.add(
        _LanguageTile(
          language: lang,
          isSelected: widget.selected.code == lang.code,
          onTap: () => Navigator.pop(context, lang),
        ),
      );
    }

    return items;
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textHint,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final Language language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      onTap: onTap,
      title: Text(
        language.name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
        ),
      ),
      subtitle: language.nativeName != null
          ? Text(
              language.nativeName!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            )
          : null,
      trailing: isSelected
          ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 20)
          : null,
    );
  }
}
