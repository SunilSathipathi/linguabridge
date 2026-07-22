import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'conversation_controller.g.dart';

enum ConversationFoundationState { idle }

@riverpod
class ConversationController extends _$ConversationController {
  @override
  ConversationFoundationState build() {
    // TODO(W1-M1): Replace placeholder with documented phase machine.
    return ConversationFoundationState.idle;
  }
}
