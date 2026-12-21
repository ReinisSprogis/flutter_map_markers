# Flutter Map Markers example

This app uses the local `flutter_map_markers` checkout and the standalone
`material_ui` package. Use Flutter 3.47.0 or later with Dart 3.13.0 or later.
From the repository root, run the following commands.

```sh
cd example
flutter pub get
flutter run
```

The example loads map tiles over the network. Open the navigation drawer
to switch between demos.

| Demo | What to try |
| --- | --- |
| Marker Demo | Move the slider to render between 100 and 20,000 markers around London. Zoom in to see individual icons. |
| Simple Marker | Tap the map to add a raindrop pin. |
| Price Tag Marker | Inspect labels drawn with the text marker preset. |
| Animated Marker | Tap the map to add an animated pin. |
| Meters to pixels | Zoom in and out to see how a 10 km radius changes on screen. |
| LatLng to Offset | Follow the lines connecting geographic coordinates on the canvas. |
| Ball Marker | Tap a custom marker to see its coordinates. |
| Icon Marker | Explore Material icons drawn with `MarkerPresets.iconMarker`. |
| Circles | Switch between radii in pixels and meters and tap a circle to see its details. |
