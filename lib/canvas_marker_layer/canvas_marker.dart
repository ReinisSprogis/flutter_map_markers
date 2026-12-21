import 'dart:ui';

import 'package:latlong2/latlong.dart' as coord;

/// Draws a marker at its projected anchor in logical pixels.
///
/// The callbacks convert distances in meters and geographic coordinates into
/// canvas coordinates. The map zoom is rounded up to the nearest integer.
typedef CanvasPainter = void Function(
  Canvas canvas,
  Offset center,
  double Function(double meters, coord.LatLng position) metersToPixels,
  Offset Function(coord.LatLng latLng, {coord.LatLng? referencePoint})
  latLngToPixelOffset,
  int zoomLevel,
);

/// Returns the precise tappable path in the same coordinates as [CanvasPainter].
typedef HitArea = Path Function(
  Offset center,
  double Function(double meters, coord.LatLng position) metersToPixels,
  Offset Function(coord.LatLng latLng, {coord.LatLng? referencePoint})
  latLngToPixelOffset,
  int zoomLevel,
);

/// Returns the marker bounds for culling and rectangular hit testing.
typedef MarkerSize = Rect Function(
  Offset center,
  double Function(double meters, coord.LatLng position) metersToPixels,
  Offset Function(coord.LatLng latLng, {coord.LatLng? referencePoint})
  latLngToPixelOffset,
  int zoomLevel,
);

/// A geographic point painted on the canvas of a `CanvasMarkerLayer`.
class CanvasMarker {
  /// Geographic location of the marker's anchor.
  coord.LatLng position;

  /// Optional path for precise hit testing, taking precedence over [size].
  ///
  /// Use the same dimensions and zoom calculations as [painter] so the
  /// tappable area follows the drawing.
  HitArea? hitArea;

  /// Draws the marker relative to its anchor. Compute reusable paints and
  /// text layouts outside this callback to avoid allocating them on each frame.
  CanvasPainter painter;

  /// Bounds for culling and, when [hitArea] is absent, hit testing.
  ///
  /// Without bounds the layer culls by anchor position alone. A marker with
  /// neither [size] nor [hitArea] does not receive taps.
  MarkerSize? size;

  /// Whether to counter-rotate the marker so it stays upright as the map turns.
  bool rotate;

  /// Callback function that is called when the marker is tapped.
  Function? onTap;

  CanvasMarker({
    required this.position,
    required this.painter,
    this.hitArea,
    this.size,
    this.rotate = false,
    this.onTap,
  });

  Map<String, dynamic> toJson() => {
    'lat': position.latitude,
    'lng': position.longitude,
  };

  /// Copy the marker with new properties.
  CanvasMarker copyWith({
    coord.LatLng? position,
    CanvasPainter? painter,
    HitArea? hitArea,
    bool? rotate,
    Function? onTap,
    Function? onDoubleTap,
    Function? onLongPress,
    Function(bool)? onHover,
  }) {
    return CanvasMarker(
      position: position ?? this.position,
      painter: painter ?? this.painter,
      hitArea: hitArea ?? this.hitArea,
      rotate: rotate ?? this.rotate,
      onTap: onTap ?? this.onTap,
    );
  }

  @override
  String toString() {
    return 'TileMarker(position: $position, painter: $painter, hitArea: $hitArea, rotateToCamera: $rotate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final CanvasMarker otherMarker = other as CanvasMarker;
    return position == otherMarker.position &&
        painter == otherMarker.painter &&
        hitArea == otherMarker.hitArea &&
        rotate == otherMarker.rotate &&
        onTap == otherMarker.onTap &&
        size == otherMarker.size;
  }

  @override
  int get hashCode {
    return position.hashCode ^
        painter.hashCode ^
        hitArea.hashCode ^
        rotate.hashCode ^
        onTap.hashCode ^
        size.hashCode;
  }
}
