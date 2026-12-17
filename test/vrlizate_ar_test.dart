import 'package:test/test.dart';
import 'package:vector_math/vector_math_64.dart';
import 'package:vrlizate_ar/vrlizate_ar.dart';

void main() {
  test('ArPose computes 3D distance, midpoint, and sanitizes non-finite inputs', () {
    final a = ArPose(position: Vector3(0, 0, 0), rotation: Quaternion.identity());
    final b = ArPose(position: Vector3(3, 4, 0), rotation: Quaternion.identity());
    expect(a.distanceTo(b), closeTo(5.0, 1e-6));
    expect(a.midpointTo(b), Vector3(1.5, 2.0, 0.0));

    final safe = ArPose.fromTranslationRotation(
      Vector3(double.nan, 2.0, double.infinity),
      Vector4(0, 0, 0, 0),
    );
    expect(safe.position, Vector3(0, 2.0, 0));
  });

  test('ArMeasurementImpl computes complete 3D room volume', () {
    final svc = ArMeasurementImpl();
    ArMeasurement span(double meters, String label) => ArMeasurement(
      pointA: ArPose(position: Vector3.zero(), rotation: Quaternion.identity()),
      pointB: ArPose(position: Vector3(meters, 0, 0), rotation: Quaternion.identity()),
      label: label,
    );

    svc.setWidth(span(4.0, 'Ancho'));
    svc.setDepth(span(5.0, 'Fondo'));
    expect(svc.isRoomComplete, isFalse);

    svc.setHeight(span(2.5, 'Altura'));
    expect(svc.isRoomComplete, isTrue);
    expect(svc.roomMeasurement.volume, closeTo(50.0, 1e-6));
    expect(svc.measurements.length, 3);
  });

  test('ArPlane evaluates area and significance threshold', () {
    final floor = ArPlane(
      id: 'floor_1',
      type: ArPlaneType.horizontalUp,
      centerPose: ArPose(position: Vector3.zero(), rotation: Quaternion.identity()),
      extentX: 3.0,
      extentZ: 4.0,
    );
    expect(floor.area, closeTo(12.0, 1e-6));
    expect(floor.isSignificant, isTrue);
  });
}
