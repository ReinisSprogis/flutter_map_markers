# Flutter Map Markers

Draw interactive markers on a single canvas in [flutter_map](https://pub.dev/packages/flutter_map).
Use a pin, label or icon preset, or draw your own shapes with Flutter's Canvas API.
The layer handles taps, skips off-screen markers and can keep markers upright when the map rotates.

![Example map with canvas markers](https://github.com/ReinisSprogis/flutter_map_markers/raw/main/screenshots/asset_one.png)

## Installation

Version `0.2.0` requires **Flutter 3.47.0 or later** and **Dart 3.13.0 or later**.
Add these entries to your app's `pubspec.yaml` and run `flutter pub get`.

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_map: ^8.4.0
  flutter_map_markers: ^0.2.0
  latlong2: ^0.10.1
  material_ui: ^1.14.0

flutter:
  uses-material-design: true
```

The example below imports `material_ui` directly. If you only use the marker API,
the library brings in `material_ui` as a dependency. Enable `uses-material-design`
when using Material icons, including the default pin in `MarkerPresets.iconMarker`.

### Upgrading from 0.1.x

- Update your version constraints as shown above, including `latlong2` if you use 0.9.x.
- The marker API is unchanged. For code using Material widgets, icons or colors,
  replace `package:flutter/material.dart` with `package:material_ui/material_ui.dart`.
  See [Flutter's migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
  for app-wide migration steps.
- If you need an older Flutter SDK, stay on the compatible 0.1.x release.

## Quick start

Paste this into `lib/main.dart` and tap the pin to show its label.
This example runs without a tile server. To display a basemap, insert your
provider's `TileLayer` before `CanvasMarkerLayer` and include the provider's attribution.

```dart
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_markers/flutter_map_markers.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: MarkerMap()));

class MarkerMap extends StatelessWidget {
  const MarkerMap({super.key});

  @override
  Widget build(BuildContext context) {
    const london = LatLng(51.5074, -0.1278);
    return Scaffold(
      body: FlutterMap(
        options: const MapOptions(initialCenter: london, initialZoom: 12),
        children: [
          CanvasMarkerLayer(
            markers: [
              MarkerPresets.raindropMarker(
                position: london,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('London')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

## Marker presets

All presets take a `position`, accept an optional `onTap` callback and stay
upright by default. Pass `rotate: false` to let a preset turn with the map.

| Preset | Options |
| --- | --- |
| `MarkerPresets.raindropMarker` | Set the radius, fill, border and inner circle colors. The tip anchors the pin to its coordinates. |
| `MarkerPresets.textMarker` | Supply `text`. Set `zoomLevelTransition` to display a dot below a chosen zoom level. |
| `MarkerPresets.iconMarker` | Supply `color`. Choose an `iconData`, `size` and `alignment`. The default icon is `Icons.location_pin`. |

```dart
final station = MarkerPresets.iconMarker(
  position: const LatLng(51.5033, -0.1132),
  iconData: Icons.train,
  color: Colors.indigo,
  size: 32,
);

final label = MarkerPresets.textMarker(
  position: const LatLng(51.5055, -0.0754),
  text: 'Tower Bridge',
  zoomLevelTransition: 12,
);
```

![More marker styles in the example app](https://github.com/ReinisSprogis/flutter_map_markers/raw/main/screenshots/asset_two.png)

## Custom painting and taps

A `CanvasMarker` needs a geographic `position` and a `painter`. The painter draws
on the canvas and returns `void`. For a custom pin, `ballMarkerPath` and
`raindropMarkerPath` each return a path and the center of the circular part.
Use that center to place an icon, a label or a second shape.

```dart
CanvasMarker buildPin(LatLng position, VoidCallback onTap) {
  final fill = Paint()..color = Colors.deepPurple;
  final dot = Paint()..color = Colors.white;

  (Path, Offset) shape(Offset anchor) =>
      MarkerPresets.ballMarkerPath(anchor, ballRadius: 15);

  return CanvasMarker(
    position: position,
    rotate: true,
    painter: (canvas, anchor, metersToPixels, latLngToPixelOffset, zoomLevel) {
      final (path, center) = shape(anchor);
      canvas.drawPath(path, fill);
      canvas.drawCircle(center, 5, dot);
    },
    size: (anchor, _, _, _) => shape(anchor).$1.getBounds(),
    hitArea: (anchor, _, _, _) => shape(anchor).$1,
    onTap: onTap,
  );
}
```

The quick start hides `latlong2`'s `Path` so this painter can use Flutter's
`Path` without an import conflict.

### Bounds and hit testing

- `size` returns a `Rect` in canvas coordinates. Include the whole drawing so it
  stays visible while its anchor moves off-screen. Without `size`, the layer
  culls by the anchor alone.
- `hitArea` returns a `Path` for precise taps. It takes precedence over `size`.
  With only `size`, the whole rectangle accepts taps. With neither, the marker
  receives no taps.
- `onTap` runs when the user presses and releases on the same marker.
- `rotate` defaults to `false` on custom markers. Set it to `true` for upright labels.

### Painter callbacks

The `CanvasPainter` type has the following signature.

```dart
void Function(
  Canvas canvas,
  Offset center,
  double Function(double meters, LatLng position) metersToPixels,
  Offset Function(LatLng latLng, {LatLng? referencePoint}) latLngToPixelOffset,
  int zoomLevel,
)
```

`center` is the projected marker anchor in logical pixels. Use
`metersToPixels(100, position)` for a 100-meter radius at the marker's latitude,
or `latLngToPixelOffset(otherPoint)` to draw a line to another coordinate.
The layer rounds the map zoom up to the next integer for `zoomLevel`.

The `size` and `hitArea` callbacks receive the same arguments except for the
canvas. Apply the same zoom and distance calculations to drawing and tap areas.
Reuse paints and lay out static text with `TextPainter.layout()` outside the painter.

## Layer options

Pass a `List<CanvasMarker>` to `CanvasMarkerLayer(markers: ...)` and adjust
the following options as needed.

| Option | Default | Effect |
| --- | --- | --- |
| `cullMarkers` | `true` | Skip painting markers outside the viewport. |
| `drawHitMarkerLast` | `false` | Repaint the tapped marker on top of overlapping markers. |
| `showDebugRect` | `false` | Outline each supplied `size` rectangle in red. |
| `showDebugHitArea` | `false` | Outline each supplied `hitArea` path in purple. |

## Run the example

From a checkout of this repository, run the [example app](example/README.md)
against the local package.

```sh
cd example
flutter pub get
flutter run
```

Open the navigation drawer to try animated pins, price labels, icon markers,
distance calculations and custom paths. In **Marker Demo**, use the slider to
change the number of markers from 100 to 20,000.

[Report an issue](https://github.com/ReinisSprogis/flutter_map_markers/issues) ·
[Changelog](CHANGELOG.md) · [License](LICENSE) ·
[Sponsor the project](https://github.com/sponsors/ReinisSprogis)
