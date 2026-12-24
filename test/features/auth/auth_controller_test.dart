import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/features/auth/presentation/controllers/auth_controller.dart';

void main() {
  test('starts logged out, signs in as demo user, logs out, and persists', () async {
    final storage = InMemoryLocalStorage();
    final first = AuthController(storage: storage);
    await first.load();
    expect(first.isAuthenticated, isFalse);

    await first.continueAsDemoUser();
    expect(first.isAuthenticated, isTrue);

    // Reloading from storage restores the active demo session.
    final second = AuthController(storage: storage);
    await second.load();
    expect(second.isAuthenticated, isTrue);

    // Logging out persists false across reloads.
    await second.logout();
    expect(second.isAuthenticated, isFalse);

    final third = AuthController(storage: storage);
    await third.load();
    expect(third.isAuthenticated, isFalse);

    // Demo re-entry works cleanly.
    await third.continueAsDemoUser();
    expect(third.isAuthenticated, isTrue);

    first.dispose();
    second.dispose();
    third.dispose();
  });
}
