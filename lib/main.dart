// lib\main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_auth_app/features/auth/presentation/home_screen.dart';
import 'package:flutter_auth_app/features/auth/presentation/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart'; // Import the generated options

// username: james.sparks@gcu.edu
// password: rootroot
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Build concrete data-layer dependencies once at app startup.
  final authRepository = FirebaseAuthRepository();

  // Provide AuthCubit globally so all auth-related screens can access it.
  // We manually inject the repository (constructor DI) without a DI framework.
  runApp(
    BlocProvider(
      create: (_) => AuthCubit(authRepository: authRepository),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Auth App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
      },
    );
  }
}
