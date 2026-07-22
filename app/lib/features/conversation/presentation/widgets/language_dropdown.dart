import 'package:flutter/material.dart';

import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

class LanguageDropdown extends StatelessWidget {
  const LanguageDropdown({
    super.key,
    required this.language,
    required this.otherSelected,
    required this.languages,
    required this.onSelect,
    required this.onDuplicateSelect,
  });

  final Language language;
  final Language otherSelected;
  final List<Language> languages;
  final ValueChanged<Language> onSelect;
  final VoidCallback onDuplicateSelect;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label:
          'Language, ${language.englishName}, ${language.nativeName}, button. Double-tap to change.',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final Language? selected = await _showLanguagePicker(context);
          if (selected == null) {
            return;
          }
          if (selected.code == otherSelected.code) {
            onDuplicateSelect();
            return;
          }
          onSelect(selected);
        },
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: kSpaceLg),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border.all(color: colorScheme.outline),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${language.nativeName} - ${language.englishName}',
                  style: textTheme.titleLarge?.copyWith(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: kSpaceSm),
              Icon(
                Icons.expand_more_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Language?> _showLanguagePicker(BuildContext context) {
    return showModalBottomSheet<Language>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) {
        return _LanguagePickerSheet(
          languages: languages,
          selected: language,
        );
      },
    );
  }
}

class _LanguagePickerSheet extends StatefulWidget {
  const _LanguagePickerSheet({required this.languages, required this.selected});

  final List<Language> languages;
  final Language selected;

  @override
  State<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<_LanguagePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<Language> filtered = widget.languages.where((Language language) {
      final String query = _query.toLowerCase();
      return language.englishName.toLowerCase().contains(query) ||
          language.nativeName.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(kSpaceLg),
              child: TextField(
                onChanged: (String value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search languages',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No languages found',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Language item = filtered[index];
                        final bool selected = item.code == widget.selected.code;
                        return ListTile(
                          minTileHeight: 56,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: kSpaceLg,
                            vertical: kSpaceMd,
                          ),
                          leading: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : const SizedBox(width: 24),
                          title: Text(
                            item.nativeName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          subtitle: Text(
                            item.englishName,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
