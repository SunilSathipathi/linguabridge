// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ConversationController)
const conversationControllerProvider = ConversationControllerProvider._();

final class ConversationControllerProvider
    extends
        $NotifierProvider<ConversationController, ConversationFoundationState> {
  const ConversationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationControllerHash();

  @$internal
  @override
  ConversationController create() => ConversationController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConversationFoundationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConversationFoundationState>(value),
    );
  }
}

String _$conversationControllerHash() =>
    r'1d370c2e2631cc5c869e6c4ad23dadbfc427fb91';

abstract class _$ConversationController
    extends $Notifier<ConversationFoundationState> {
  ConversationFoundationState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref
            as $Ref<ConversationFoundationState, ConversationFoundationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ConversationFoundationState,
                ConversationFoundationState
              >,
              ConversationFoundationState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
