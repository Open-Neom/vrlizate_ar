## 1.0.0

- Extracted pure-Dart AR measurement and spatial plane contract from Open Neom into the public VRlizate SDK:
  - Normalized `ArPose`, `ArPlane`, `ArHitResult`, `ArMeasurement`, and `ArRoomMeasurement` models (`vector_math_64`).
  - `ArMeasurementService` and bounded `ArMeasurementImpl` (up to 512 measurements, 3D room width/depth/height/volume computation).
  - Pluggable `ArService` interface and deterministic `StubArService` for headless testing and ARCore/ARKit host adapters.
