// lib\features\auth\presentation\login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_auth_app/features/auth/presentation/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            // Listen for authentication success to navigate to Home
            if (state is AuthAuthenticated) {
              Navigator.pushReplacementNamed(context, '/home');
            } else if (state is AuthError) {
              // Optionally show a snackbar for errors
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email"),
                ),
                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(labelText: "Password"),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                // Login button (disabled while loading)
                ElevatedButton(
                  onPressed: (state is AuthLoading)
                      ? null
                      : () {
                          // Trigger the Login event
                          final email = emailController.text;
                          final password = passwordController.text;
                          context.read<AuthCubit>().login(email, password);
                        },
                  child: (state is AuthLoading)
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Login"),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to Registration screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RegisterScreen()),
                    );
                  },
                  child: Text("No account? Register here"),
                ),
                // Display error message if any
                if (state is AuthError) ...[
                  SizedBox(height: 8),
                  Text(state.message, style: TextStyle(color: Colors.red)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
