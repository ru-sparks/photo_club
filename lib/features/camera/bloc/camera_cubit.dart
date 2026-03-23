// lib\features\camera\bloc\camera_cubit.dart
import 'package:flutter_auth_app/features/camera/bloc/camera_state.dart';
import 'package:flutter_auth_app/features/camera/data/camera_repository.dart';
import 'package:flutter_auth_app/features/location/data/location_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CameraCubit extends Cubit<CameraState> {
  final ICameraRepository cameraRepository;
  final ILocationRepository locationRepository;

  CameraCubit(this.cameraRepository, this.locationRepository)
    : super(CameraInitial());

  Future<void> takePhoto() async {
    String? path = await cameraRepository.capture();

    if (path != null) {
      try {
        var location = await locationRepository.getCurrentLocation();
        emit(CameraSuccess(path, location));
      } catch (e) {
        emit(CameraFailure(e.toString()));
      }
    } else {
      emit(CameraCancelled());
    }
  }

  Future<void> uploadImage(String path, LocationPoint location) async {
    emit(CameraUploading());
    try {
      await cameraRepository.uploadImageToFirestore(path, location);
      emit(CameraUploadSuccess());
    } catch (e) {
      emit(CameraFailure(e.toString()));
    }
  }
}
