import 'dart:async';

import 'package:geolocator/geolocator.dart';

enum LocationProblem {
  serviceDisabled,
  denied,
  deniedForever,
  failed,
}

class LocationException implements Exception {
  final LocationProblem problem;
  const LocationException(this.problem);
}

class LocationService {

  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(LocationProblem.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(LocationProblem.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationProblem.deniedForever);
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );
    } on TimeoutException {
      throw const LocationException(LocationProblem.failed);
    } catch (_) {
      throw const LocationException(LocationProblem.failed);
    }
  }
}
