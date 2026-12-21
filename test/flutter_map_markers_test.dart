import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_markers/flutter_map_markers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const london = LatLng(51.5074, -0.1278);

  testWidgets('Material icon markers receive taps inside their bounds', (
    tester,
  ) async {
    var taps = 0;
    final pin = MarkerPresets.iconMarker(
      position: london,
      color: Colors.indigo,
      size: 32,
      onTap: () => taps++,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMap(
          options: const MapOptions(initialCenter: london, initialZoom: 12),
          children: [
            CanvasMarkerLayer(
              markers: [
                MarkerPresets.textMarker(
                  position: const LatLng(51.51, -0.08),
                  text: 'Tower of London',
                ),
                pin,
              ],
              showDebugRect: true,
              showDebugHitArea: true,
            ),
          ],
        ),
      ),
    );

    final center = tester.getCenter(find.byType(FlutterMap));
    await tester.tapAt(center - const Offset(0, 10));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await tester.tapAt(center + const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
