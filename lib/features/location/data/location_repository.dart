// lib\features\location\data\location_repository.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';

/// Lightweight domain model to decouple UI/domain from the plugin type.
class LocationPoint {
  final double latitude;
  final double longitude;
  final double? accuracy; // meters
  final double? altitude; // meters above sea level
  final double? heading; // degrees
  final double? speed; // m/s
  final DateTime timestamp;

  const LocationPoint({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.altitude,
    this.heading,
    this.speed,
    required this.timestamp,
  });

  factory LocationPoint.fromPosition(Position p) => LocationPoint(
    latitude: p.latitude,
    longitude: p.longitude,
    accuracy: p.accuracy,
    altitude: p.altitude,
    heading: p.heading,
    speed: p.speed,
    timestamp: p.timestamp,
  );

  @override
  String toString() =>
      'LocationPoint(lat=$latitude, lon=$longitude, acc=${accuracy ?? '-'}m @ $timestamp)';
}

/// Failures your app can switch on without depending on plugin types.
enum LocationFailure {
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  timeout,
  unknown,
}

/// Repository contract
abstract class ILocationRepository {
  /// One-shot fix (throws [LocationFailure] on error).
  Future<LocationPoint> getCurrentLocation({
    LocationAccuracy accuracy = LocationAccuracy.high,
    Duration? timeout,
    bool requestIfNeeded = true,
  });

  /// Continuous updates (adds [LocationFailure] to stream as an error).
  Stream<LocationPoint> watch({
    LocationAccuracy accuracy = LocationAccuracy.best,
    int distanceFilterMeters = 10,
    bool requestIfNeeded = true,
  });

  /// Ensure services + permissions are OK. Returns null if ready.
  Future<LocationFailure?> ensureReady({bool requestIfNeeded = true});

  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}

/// Concrete implementation backed by `geolocator`.
class GeolocatorLocationRepository implements ILocationRepository {
  const GeolocatorLocationRepository();

  @override
  Future<LocationPoint> getCurrentLocation({
    LocationAccuracy accuracy = LocationAccuracy.high,
    Duration? timeout,
    bool requestIfNeeded = true,
  }) async {
    final failure = await ensureReady(requestIfNeeded: requestIfNeeded);
    if (failure != null) throw failure;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
      );
      return LocationPoint.fromPosition(pos);
    } on TimeoutException {
      throw LocationFailure.timeout;
    } catch (_) {
      throw LocationFailure.unknown;
    }
  }

  @override
  Stream<LocationPoint> watch({
    LocationAccuracy accuracy = LocationAccuracy.best,
    int distanceFilterMeters = 10,
    bool requestIfNeeded = true,
  }) async* {
    final failure = await ensureReady(requestIfNeeded: requestIfNeeded);
    if (failure != null) {
      yield* Stream<LocationPoint>.error(failure);
      return;
    }

    final settings = LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceFilterMeters, // meters
    );

    try {
      yield* Geolocator.getPositionStream(
        locationSettings: settings,
      ).map(LocationPoint.fromPosition);
    } catch (_) {
      yield* Stream<LocationPoint>.error(LocationFailure.unknown);
    }
  }

  @override
  Future<LocationFailure?> ensureReady({bool requestIfNeeded = true}) async {
    // Services on?
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationFailure.servicesDisabled;

    // Permissions
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied && requestIfNeeded) {
      perm = await Geolocator.requestPermission();
    }

    switch (perm) {
      case LocationPermission.denied:
        return LocationFailure.permissionDenied;
      case LocationPermission.deniedForever:
        return LocationFailure.permissionPermanentlyDenied;
      case LocationPermission.always:
      case LocationPermission.whileInUse:
      case LocationPermission.unableToDetermine:
        return null; // Let the call surface any runtime errors
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
