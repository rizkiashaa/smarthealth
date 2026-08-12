import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  final List<Map<String, dynamic>> locations;

  const MapScreen({super.key, required this.locations});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.locations.isEmpty) return;
      final points = widget.locations.map((loc) => LatLng(loc['lat'] as double, loc['lng'] as double)).toList();
      if (points.length == 1) {
        _mapController.move(points.first, 15);
      } else {
        final bounds = LatLngBounds.fromPoints(points);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(50),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.locations.isNotEmpty
        ? LatLng(widget.locations.first['lat'] as double, widget.locations.first['lng'] as double)
        : const LatLng(-6.200000, 106.816666);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lokasi'),
        backgroundColor: const Color(0xFF1F8A70),
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.smarthealth',
          ),
          MarkerLayer(
            markers: widget.locations.map((loc) {
              final point = LatLng(loc['lat'] as double, loc['lng'] as double);
              return Marker(
                point: point,
                width: 48,
                height: 48,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(loc['name'] ?? 'Lokasi'),
                        content: Text('Lat: ${loc['lat']}, Lng: ${loc['lng']}'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Tutup'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.of(context).pop();
                              final lat = loc['lat'] as double;
                              final lng = loc['lng'] as double;
                              final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
                              if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka aplikasi navigasi')));
                              }
                            },
                            child: const Text('Navigasi'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
