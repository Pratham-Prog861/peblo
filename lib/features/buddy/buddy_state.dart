import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BuddyState {
  idle,
  reading,
  thinking,
  happy,
  sad
}

class BuddyNotifier extends StateNotifier<BuddyState> {
  BuddyNotifier() : super(BuddyState.idle);

  /// Updates the buddy's state.
  void setBuddyState(BuddyState newState) {
    state = newState;
  }

  /// Reset to idle.
  void reset() {
    state = BuddyState.idle;
  }
}

/// A provider that exposes the current BuddyState.
final buddyStateProvider = StateNotifierProvider<BuddyNotifier, BuddyState>((ref) {
  return BuddyNotifier();
});
