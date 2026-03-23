// lib\features\camera\bloc\camera_state.dart
import 'package:flutter_auth_app/features/location/data/location_repository.dart';

abstract class CameraState {}

class CameraInitial extends CameraState {}

class CameraSuccess extends CameraState {
  final String imagePath;
  final LocationPoint location;
  CameraSuccess(this.imagePath, this.location);
}

class CameraCancelled extends CameraState {}

class CameraUploading extends CameraState {}

class CameraUploadSuccess extends CameraState {}

class CameraFailure extends CameraState {
  final String error;
  CameraFailure(this.error);
}
