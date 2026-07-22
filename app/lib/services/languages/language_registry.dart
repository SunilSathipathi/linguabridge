import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'language_registry.g.dart';

class Language {
  const Language({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  final String code;
  final String nativeName;
  final String englishName;
}

class LanguageRegistry {
  const LanguageRegistry(this.supportedLanguages);

  final List<Language> supportedLanguages;
}

@Riverpod(keepAlive: true)
LanguageRegistry languageRegistry(Ref ref) {
  // TODO(W2-M2): Verify full list against active Sarvam model support.
  return const LanguageRegistry(<Language>[
    Language(code: 'en', nativeName: 'English', englishName: 'English'),
    Language(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    Language(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    Language(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
  ]);
}
