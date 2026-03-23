// CameraScreen.dart
//
// This screen demonstrates a clean, idiomatic Flutter + Bloc pattern:
// - The screen is a StatelessWidget.
// - A BlocProvider makes a CameraCubit available to the subtree.
// - The Scaffold provides the Material page frame (AppBar, body, SnackBars).
// - The AppBar can call cubit actions directly using `context.read<CameraCubit>()`.
// - The body rebuilds based on CameraState using BlocBuilder.
// - A helper method `_upload` shows how to upload a file to Firebase Storage
//   and provide user feedback via SnackBars.
//
// Key mental model:
//   UI = f(state). When state changes, the part of the widget tree wrapped by
//   BlocBuilder rebuilds, and the UI updates accordingly.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/location/data/location_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_auth_app/features/camera/bloc/camera_cubit.dart';
import 'package:flutter_auth_app/features/camera/bloc/camera_state.dart';
import 'package:flutter_auth_app/features/camera/data/camera_repository.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ---------------------------
    // BlocProvider scope
    // ---------------------------
    // We place BlocProvider ABOVE the Scaffold so BOTH the AppBar and the body
    // can access the same CameraCubit instance. That allows AppBar actions
    // (like a "camera" icon) to dispatch cubit methods.
    //
    // `create:` constructs the cubit once for this subtree.
    // Flutter/Bloc disposes it automatically when this widget is removed.
    return BlocProvider(
      create: (_) =>
          CameraCubit(CameraRepository(), GeolocatorLocationRepository()),
      child: Scaffold(
        // ---------------------------
        // Scaffold: Material page frame
        // ---------------------------
        // Scaffold gives us:
        // - AppBar with automatic back arrow when this route is pushed.
        // - A "body" slot for the main content.
        // - A ScaffoldMessenger (via context), used by SnackBars.
        appBar: AppBar(
          title: const Text('Camera Page'),

          // AppBar actions can call cubit methods directly.
          // We use inline reads: `context.read<CameraCubit>()`
          // This fetches the cubit WITHOUT subscribing the AppBar to rebuilds.
          // (i.e., AppBar will not rebuild when state changes — which is fine.)
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Icon(
                Icons.camera, // or any other icon
                color: Colors.black,
                size: 28.0,
              ),
            ),
          ],
        ),

        // ---------------------------
        // Body: reacts to state
        // ---------------------------
        // Only the BODY is wrapped in BlocBuilder, so only it rebuilds when
        // CameraState changes. The AppBar remains stable, avoiding unnecessary
        // redraws and keeping the UI snappy.
        body: BlocConsumer<CameraCubit, CameraState>(
          listener: (context, state) {
            // Listen for upload success/failure to show SnackBars.
            if (state is CameraUploadSuccess) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Upload succeeded ✓')),
                );
              }
            } else if (state is CameraFailure) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Upload failed: ${state.error}')),
                );
              }
            }
          },
          builder: (context, state) {
            // If we have a successful photo capture, show a preview & actions.
            if (state is CameraSuccess) {
              return Padding(
                padding: const EdgeInsets.all(16),

                // Column layout:
                //  - file path text
                //  - the image preview (Expanded so it scales nicely)
                //  - action buttons (Retake / Upload)
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Show where the image was stored (useful for debugging).
                    Text(
                      'Saved at:\n${state.imagePath}\n Latitude: ${state.location.latitude} Longitude: ${state.location.longitude}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // Image preview:
                    // Wrap in Expanded to avoid overflow on small screens.
                    Expanded(
                      child: Image.file(
                        File(state.imagePath),
                        fit: BoxFit.contain, // maintain aspect, no cropping
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Action row: Retake and Upload
                    // Both buttons call cubit methods.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Retake simply triggers the cubit to capture again.
                        ElevatedButton.icon(
                          onPressed: () =>
                              context.read<CameraCubit>().takePhoto(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retake'),
                        ),
                        const SizedBox(width: 12),

                        // Upload moves the file to Firebase Storage.
                        // We keep upload logic OUTSIDE the cubit here to keep
                        // the example focused on UI + simple side effects.
                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<CameraCubit>().uploadImage(
                              state.imagePath,
                              state.location,
                            );
                          },
                          icon: const Icon(Icons.cloud_upload),
                          label: const Text('Upload Photo'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }

            // Default/initial UI:
            // Encourage the user to take a photo. This covers states like
            // initial, loading (if you add one), or after a cancel.
            return Center(
              child: IconButton(
                icon: Icon(Icons.camera, size: 64),
                color: Colors.red,
                tooltip: 'Take Photo',
                onPressed: () => context.read<CameraCubit>().takePhoto(),
              ),
            );
          },
        ),
      ),
    );
  }
}
