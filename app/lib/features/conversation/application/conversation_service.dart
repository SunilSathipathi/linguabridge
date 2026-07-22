/// Strategy boundary for conversation sessions.
///
/// TODO(W2+): Add paired-device session implementation and wiring.
abstract interface class ConversationService {
  const ConversationService();
}

/// Split-screen local session used by v1 foundation.
final class SplitScreenSession implements ConversationService {
  const SplitScreenSession();
}

/// Placeholder for future networked two-device mode.
final class PairedDeviceSession implements ConversationService {
  const PairedDeviceSession();
}
