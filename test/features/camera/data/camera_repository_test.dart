import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_auth_app/features/camera/data/camera_repository.dart';
import 'package:flutter_auth_app/features/location/data/location_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

/// Mock class to simulate image picking behavior without invoking real device camera
class MockImagePicker extends Mock implements ImagePicker {}

void main() {
  // Declare shared test variables
  late MockImagePicker mockPicker;
  late CameraRepository cameraRepository;

  // Register fallback for enum used in mocktail
  setUpAll(() {
    registerFallbackValue(ImageSource.camera);
  });

  // Reset before each test to ensure clean state
  setUp(() {
    mockPicker = MockImagePicker();
    cameraRepository = CameraRepository(picker: mockPicker);
  });

  group('CameraRepository', () {
    /// 📸 Ritual 1: Validate image capture returns a valid path
    test('capture returns file path when image is picked', () async {
      // 🧙 Simulate a successful image pick with a mock file path
      final mockXFile = XFile('/mock/path/image.jpg');
      when(
        () => mockPicker.pickImage(source: ImageSource.camera),
      ).thenAnswer((_) async => mockXFile);

      // Invoke the capture method
      final result = await cameraRepository.capture();

      // Assert the returned path matches expectation
      expect(result, '/mock/path/image.jpg');
    });

    /// Ritual 2: Validate null return when user cancels image capture
    test('capture returns null when user cancels', () async {
      //Simulate user cancellation (no image picked)
      when(
        () => mockPicker.pickImage(source: ImageSource.camera),
      ).thenAnswer((_) async => null);

      //Invoke the capture method
      final result = await cameraRepository.capture();

      // Assert that result is null
      expect(result, isNull);
    });

    /// Ritual 3: Validate upload throws if file does not exist
    test('uploadImageToFirestore throws if file does not exist', () async {
      // Provide a fake path and location
      final fakePath = '/nonexistent/image.jpg';
      final location = LocationPoint(
        latitude: 33.4484,
        longitude: -112.0740,
        timestamp: DateTime.now(),
      );

      // Expect an exception due to missing file
      expect(
        () => cameraRepository.uploadImageToFirestore(fakePath, location),
        throwsException,
      );
    });

    // Optional: Firebase upload success test could be added here
    // Requires mocking FirebaseStorage and Reference objects
    // Ideal for integration or widget-level tests
  });
}
