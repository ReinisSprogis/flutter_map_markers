## 0.2.0 - 2026-12-21

- **Breaking SDK requirement** — Flutter 3.47.0 and Dart 3.13.0 are now the minimum supported versions.
- Migrated the marker presets, debug overlays and example app to the standalone `material_ui` package. The public marker API is unchanged.
- Updated the minimum dependency versions to `flutter_map` 8.4.0, `latlong2` 0.10.1 and `vector_math` 2.4.4. Apps on `latlong2` 0.9.x need to update their constraint.
- Fixed icon rendering for fonts supplied by another package by using `IconData.fontPackage`.
- Updated the example to use the local library and added widget tests for marker taps and the navigation drawer.

## 0.1.2 - 2026-07-26

- Updated dependencies to support `flutter_map` 8.3.1 and `latlong2` >=0.9.1 <0.11.0.

## 0.1.1 - 2025-12-22

- Fixed screenshot rendering on pub.dev.

## 0.1.0 - 2025-12-22

- Initial release of `flutter_map_markers`.
