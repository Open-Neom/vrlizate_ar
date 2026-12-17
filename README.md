# vrlizate_ar

![Arquitectura de vrlizate_ar](doc/overview.png)

Modelos normalizados de **Realidad Aumentada (ARCore / ARKit)**, detección de planos físicos, medición espacial punto a punto y cálculo de volumen de habitaciones en **Pure Dart** para el **VRlizate SDK** (`v1.0.0`).

> **100 % Pure Dart** (sin plugins legacy rotos ni dependencias privadas). Conéctalo directamente a [`vrlizate_native`](../vrlizate_native/README.md) (ARCore 1.56), a `vrlizate_scene` o a tu propio adaptador ARKit/ARCore mediante `ArService`. Consulta [CHANGELOG.md](CHANGELOG.md).

---

## ¿Qué resuelve y cuándo usarlo?

- **Medición espacial de objetos y habitaciones:** calcula distancias métricas exactas (`m`/`cm`), puntos medios, ancho/fondo/altura y volumen en m³ (`ArMeasurementImpl` + `ArRoomMeasurement`).
- **Normalización ARCore ↔ ARKit (`ArPose`):** convierte matrices `Matrix4` de ARKit o traslación+cuaternión de ARCore a un solo modelo sanitizado contra valores `NaN`/infinitos.
- **Evaluación de planos reales (`ArPlane`, `ArHitResult`):** clasifica pisos, techos y paredes verticales con cálculo de área y umbral de significancia (`> 0.5 m²`).
- **Pruebas headless sin cámara:** incluye `StubArService` para probar flujos de escaneo AR en CI y escritorio.

---

## Instalación

```yaml
dependencies:
  vrlizate_ar: ^1.0.0
  vector_math: ^2.1.4
```

---

## Ejemplos de implementación

Ejecuta los 3 escenarios completos con `dart run example/vrlizate_ar_example.dart` ([ver código](example/vrlizate_ar_example.dart)).

### 1. Medir una distancia punto a punto en 3D

```dart
import 'package:vector_math/vector_math_64.dart';
import 'package:vrlizate_ar/vrlizate_ar.dart';

final deskWidth = ArMeasurement(
  pointA: ArPose(position: Vector3(0, 0, -1.5), rotation: Quaternion.identity()),
  pointB: ArPose(position: Vector3(2.4, 0, -1.5), rotation: Quaternion.identity()),
  label: 'Escritorio',
);
print(deskWidth.formattedDistance); // "2.40 m"
```

### 2. Escanear las 3 dimensiones de una habitación y obtener volumen en m³

```dart
final svc = ArMeasurementImpl()
  ..setWidth(widthMeasurement)
  ..setDepth(depthMeasurement)
  ..setHeight(heightMeasurement);

if (svc.isRoomComplete) {
  print('Volumen: ${svc.roomMeasurement.volume.toStringAsFixed(1)} m³');
}
```

### 3. Filtrar planos físicos significativos detectados por ARCore/ARKit

```dart
final floor = ArPlane(
  id: 'plane_floor_01',
  type: ArPlaneType.horizontalUp,
  centerPose: ArPose(position: Vector3(0, 0, -2), rotation: Quaternion.identity()),
  extentX: 3.5,
  extentZ: 4.0,
);
if (floor.isSignificant) {
  print('Superficie útil: ${floor.area} m²');
}
```

---

## API principal

| Clase | Rol principal |
| --- | --- |
| `ArPose` | Pose 3D normalizada (`fromMatrix4` ARKit / `fromTranslationRotation` ARCore), `distanceTo` y `midpointTo`. |
| `ArPlane` & `ArHitResult` | Superficies detectadas (`horizontalUp`, `horizontalDown`, `vertical`) y resultados de *hit-test*. |
| `ArMeasurement` & `ArRoomMeasurement` | Medición punto a punto con sanitización de etiquetas y modelo de volumen de sala. |
| `ArMeasurementService` & `ArMeasurementImpl` | Registro acotado (máx. 512 mediciones) de sesión y cálculo de sala completa. |
| `ArService` & `StubArService` | Contrato pluggable de motor AR nativo + implementación determinista para pruebas. |

---

## Verificación

```sh
dart pub get
dart analyze
dart test
dart run example/vrlizate_ar_example.dart
```

## Licencia

Apache License 2.0 — consulta [LICENSE](LICENSE).
