// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lingua_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(linguaApi)
const linguaApiProvider = LinguaApiProvider._();

final class LinguaApiProvider
    extends $FunctionalProvider<LinguaApi, LinguaApi, LinguaApi>
    with $Provider<LinguaApi> {
  const LinguaApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linguaApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linguaApiHash();

  @$internal
  @override
  $ProviderElement<LinguaApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LinguaApi create(Ref ref) {
    return linguaApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LinguaApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LinguaApi>(value),
    );
  }
}

String _$linguaApiHash() => r'689038842b3c526b9e12de38bcf59e37ee3556a6';
