import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';

// 🧪 Mock class to simulate FirebaseAuth behavior
class MockFirebaseAuth extends Mock implements FirebaseAuth {}

void main() {
  // 🔒 Declare test-scoped variables
  late MockFirebaseAuth mockAuth;
  late AuthCubit cubit;

  // 🧭 Setup: runs before each test
  setUp(() {
    mockAuth = MockFirebaseAuth(); // Creates a mock FirebaseAuth instance
    cubit = AuthCubit(firebaseAuth: mockAuth); // Injects mock into the cubit
  });

  // Teardown: runs after each test
  tearDown(() async {
    await cubit.close(); // Ensures cubit is properly disposed
  });

  // Grouping related tests under 'AuthCubit'
  group('AuthCubit', () {
    test('initial state should be AuthUnauthenticated', () {
      // Verifies the cubit starts in the correct state
      expect(cubit.state, isA<AuthUnauthenticated>());
    });
    // Add more tests here, e.g.:
    // - login success
    // - login failure
    // - logout behavior
    // - error handling
  });
}
