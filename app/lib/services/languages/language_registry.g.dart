// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'language_registry.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(languageRegistry)
const languageRegistryProvider = LanguageRegistryProvider._();

final class LanguageRegistryProvider
    extends
        $FunctionalProvider<
          LanguageRegistry,
          LanguageRegistry,
          LanguageRegistry
        >
    with $Provider<LanguageRegistry> {
  const LanguageRegistryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'languageRegistryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageRegistryHash();

  @$internal
  @override
  $ProviderElement<LanguageRegistry> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LanguageRegistry create(Ref ref) {
    return languageRegistry(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LanguageRegistry value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LanguageRegistry>(value),
    );
  }
}

String _$languageRegistryHash() => r'8d4452c46ac876a0e34160cd3ab28668b2597a84';
