import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/presentation/login_screen.dart';

// 🔧 Mock class to simulate FirebaseAuth behavior without hitting the network
class MockFirebaseAuth extends Mock implements FirebaseAuth {}

void main() {
  // 🔒 Declare test-scoped variables for reuse
  late MockFirebaseAuth mockAuth;
  late AuthCubit cubit;

  // 🧪 Setup before each test: create mock and cubit
  setUp(() {
    mockAuth = MockFirebaseAuth(); // Simulates FirebaseAuth
    cubit = AuthCubit(firebaseAuth: mockAuth); // Injects mock into the cubit
  });

  // 🧼 Cleanup after each test: close the cubit to release resources
  tearDown(() async {
    await cubit.close();
  });

  // 🧭 Widget test: ensures LoginScreen renders and has access to AuthCubit
  testWidgets('LoginScreen renders with AuthCubit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        // Provides routing and theming context
        home: BlocProvider<AuthCubit>.value(
          // Injects the cubit into the widget tree
          value: cubit, // Uses the test cubit created in setUp
          child: LoginScreen(), // The widget under test
        ),
      ),
    );

    // ✅ Assertion: confirms LoginScreen is present in the widget tree
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
