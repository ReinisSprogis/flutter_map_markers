import 'package:flutter_map_markers_example/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the Material drawer opens and shows marker demos', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: AppBar(), drawer: const AppDrawer()),
      ),
    );

    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();

    expect(find.text('Marker Demo'), findsOneWidget);
    expect(find.text('Simple Marker'), findsOneWidget);
    expect(find.byIcon(Icons.pin_drop), findsOneWidget);
  });
}
