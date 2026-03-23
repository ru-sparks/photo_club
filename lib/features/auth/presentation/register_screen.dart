// lib\features\auth\presentation\register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  RegisterScreen({super.key});
  // Optionally, a confirm password controller if implementing that feature

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              // On successful sign-up, navigate to home (user is logged in)
              Navigator.pushReplacementNamed(context, '/home');
            } else if (state is AuthError) {
              // Show error (e.g., email already in use)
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
                ElevatedButton(
                  onPressed: (state is AuthLoading)
                      ? null
                      : () {
                          final email = emailController.text;
                          final password = passwordController.text;
                          context.read<AuthCubit>().register(email, password);
                        },
                  child: (state is AuthLoading)
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Sign Up"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // go back to Login
                  },
                  child: Text("Already have an account? Go to Login"),
                ),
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
