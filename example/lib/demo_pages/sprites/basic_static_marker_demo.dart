import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_markers/flutter_map_markers.dart';
import 'package:flutter_map_markers_example/app_drawer.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

class BasicStaticMarkerDemo extends StatefulWidget {
  const BasicStaticMarkerDemo({super.key});

  @override
  State<BasicStaticMarkerDemo> createState() => _BasicStaticMarkerDemoState();
}

class _BasicStaticMarkerDemoState extends State<BasicStaticMarkerDemo> {
  List<SpriteFrameMarker> markers = [];
   SpriteAtlas? atlas;

  @override
  void initState() {
    super.initState();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadAtlas();
      });
  }

  Future<void> _loadAtlas() async {
    final image = await SpriteUtil.loadAtlasImageFromAssets('assets/single_marker.png');
    atlas = SpriteAtlas.horizontal(image: image, spriteCount: 1, spriteWidth: 64, spriteHeight: 64);
    _addMarker(LatLng(51.5074, -0.1278)); //London
  }

  void _addMarker(LatLng position) {
    final uniqueId = Uuid().v4(); // Generate a unique ID for the marker
    final marker = SpriteFrameMarker(
      id: uniqueId,
      position: position,
      currentSpriteRef: SpriteRef(0,0),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Marker removed')));
          markers.removeWhere((m) => m.id == uniqueId);
          setState(() {});
        },
      );
      markers.add(marker);

      //Rebuild when ready
      setState(() {});
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(),
      appBar: AppBar(
        title:  Text('Basic SpriteFrameMarker Demo ${markers.length}'),
      ),
      body: (markers.isEmpty || atlas == null) ? CircularProgressIndicator() : 
      FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(51.5074, -0.1278),
          onTap: (tapPosition, point) {
            _addMarker(point);
          },
          onPointerHover: (event, point) {
            _addMarker(point);
          },
        ),
     
        children: [
          //Add your tile layer here
          SpriteMarkerLayer(atlases: SpriteAtlasSet([atlas!]), markers: markers)
        ])
      
    );
  }
}