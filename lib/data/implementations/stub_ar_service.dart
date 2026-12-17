import 'dart:async';

import '../../domain/models/ar_enums.dart';
import '../../domain/models/ar_hit_result.dart';
import '../../domain/models/ar_measurement.dart';
import '../../domain/models/ar_plane.dart';
import '../../domain/use_cases/ar_service.dart';

/// Deterministic, headless [ArService] implementation for unit tests, desktop
/// previews, and devices without ARCore/ARKit hardware.
class StubArService implements ArService {
  final StreamController<ArPlane> _planes =
      StreamController<ArPlane>.broadcast();
  final Map<String, ArHitResult> _markers = <String, ArHitResult>{};
  int _nextMarkerId = 1;

  @override
  ArPlatform get platform => ArPlatform.none;

  @override
  Future<bool> isSupported() async => false;

  @override
  ArTrackingState get trackingState => ArTrackingState.notAvailable;

  @override
  Stream<ArPlane> get onPlaneDetected => _planes.stream;

  /// Emits a synthetic [plane] into [onPlaneDetected] for tests and previews.
  void emitSyntheticPlane(ArPlane plane) {
    if (!_planes.isClosed) _planes.add(plane);
  }

  @override
  Future<List<ArHitResult>> hitTest(double screenX, double screenY) async =>
      const <ArHitResult>[];

  @override
  Future<String> addMarker(ArHitResult hitResult, {String? label}) async {
    final id = 'stub_marker_${_nextMarkerId++}';
    _markers[id] = hitResult;
    return id;
  }

  @override
  Future<void> removeMarker(String markerId) async {
    _markers.remove(markerId);
  }

  @override
  Future<void> clearMarkers() async {
    _markers.clear();
  }

  @override
  Future<void> addDistanceLine(
    String markerIdA,
    String markerIdB,
    ArMeasurement measurement,
  ) async {}

  @override
  Future<void> dispose() async {
    _markers.clear();
    await _planes.close();
  }
}
