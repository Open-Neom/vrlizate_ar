import 'package:vector_math/vector_math_64.dart';
import 'package:vrlizate_ar/vrlizate_ar.dart';

/// Escenario 1: Medir distancia punto a punto en metros y centímetros (`ArMeasurement`).
void scenarioPointToPointMeasurement() {
  final cornerA = ArPose(
    position: Vector3(0.0, 0.0, -1.5),
    rotation: Quaternion.identity(),
  );
  final cornerB = ArPose(
    position: Vector3(2.4, 0.0, -1.5),
    rotation: Quaternion.identity(),
  );
  final deskWidth = ArMeasurement(
    pointA: cornerA,
    pointB: cornerB,
    label: 'Escritorio principal',
  );

  assert((deskWidth.distanceM - 2.4).abs() < 1e-6);
  print(
    '[1] Medición "${deskWidth.label}": ${deskWidth.formattedDistance} '
    '(punto medio=${deskWidth.midpoint})',
  );
}

/// Escenario 2: Escanear las 3 dimensiones de una habitación y calcular su volumen en m³.
void scenarioRoomVolumeScan() {
  final service = ArMeasurementImpl();

  ArMeasurement axis(double m, String label) => ArMeasurement(
    pointA: ArPose(position: Vector3.zero(), rotation: Quaternion.identity()),
    pointB: ArPose(position: Vector3(m, 0, 0), rotation: Quaternion.identity()),
    label: label,
  );

  service.setWidth(axis(4.2, 'Ancho'));
  service.setDepth(axis(5.0, 'Largo'));
  service.setHeight(axis(2.6, 'Altura'));

  assert(service.isRoomComplete);
  final room = service.roomMeasurement;
  print(
    '[2] Habitación escaneada: ${room.width}×${room.depth}×${room.height} m '
    '= ${room.volume.toStringAsFixed(1)} m³',
  );
}

/// Escenario 3: Evaluar planos físicos detectados por ARCore/ARKit (`ArPlane`).
void scenarioPlaneSurfaceEvaluation() {
  final floor = ArPlane(
    id: 'plane_floor_01',
    type: ArPlaneType.horizontalUp,
    centerPose: ArPose(
      position: Vector3(0, 0, -2),
      rotation: Quaternion.identity(),
    ),
    extentX: 3.5,
    extentZ: 4.0,
  );
  assert(floor.isSignificant && floor.area == 14.0);
  print('[3] Plano detectado: $floor (área=${floor.area.toStringAsFixed(1)} m²)');
}

void main() {
  scenarioPointToPointMeasurement();
  scenarioRoomVolumeScan();
  scenarioPlaneSurfaceEvaluation();
}
