// lib\features\auth\presentation\home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_auth_app/features/camera/presentation/camera_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // Get the current state to retrieve user info if needed
    final state = context.watch<AuthCubit>().state;
    String? userEmail;
    if (state is AuthAuthenticated) {
      userEmail = state.userEmail;
    }
    return Scaffold(
      appBar: AppBar(title: Text("Home")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              userEmail != null ? "Welcome, $userEmail!" : "Welcome!",
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Dispatch logout event
                context.read<AuthCubit>().logout();
                // After logout, navigate to login (replace current screen)
                Navigator.pushReplacementNamed(context, '/');
              },
              child: Text("Logout"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CameraScreen()),
                );
              },

              child: Text("Camera Page"),
            ),
          ],
        ),
      ),
    );
  }
}
