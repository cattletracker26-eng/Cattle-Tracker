import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/firestore_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_colors.dart';

/// Map screen with OpenStreetMap and real-time cattle locations from Firestore
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Center coordinates provided by user
  static const double centerLat = 7.864915252064388;
  static const double centerLng = 125.05414031677662;
  static final LatLng center = LatLng(centerLat, centerLng);

  bool _isSatelliteView = false;

  // Geofence radius in meters
  static const double geofenceRadius = 100.0;

  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final userId = _auth.currentUser?.uid;

    return Stack(
      children: [
        Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              color: AppColors.darkGreen,
              width: double.infinity,
              child: const SafeArea(
                bottom: false,
                child: Text(
                  'Real-Time Map',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Map
            Expanded(
              child: userId == null
                  ? const Center(child: Text('Please log in to see the map'))
                  : StreamBuilder<QuerySnapshot>(
                      stream: _firestoreService.getCattleStream(),
                      builder: (context, cattleSnapshot) {
                        // Handle tracker stream with error handling
                        return StreamBuilder<QuerySnapshot>(
                          stream: TrackingService()
                              .getAllTrackersStream()
                              .handleError((error) {
                                // Log error but don't crash
                                debugPrint('Tracker stream error: $error');
                              }),
                          builder: (context, trackerSnapshot) {
                            // Handle errors gracefully
                            if (cattleSnapshot.hasError ||
                                trackerSnapshot.hasError) {
                              final error =
                                  trackerSnapshot.error ?? cattleSnapshot.error;
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                        size: 48,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Map Error',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        error.toString(),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.red.withOpacity(0.7),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'This might be a Firestore security rules issue.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            // Show loading while waiting for data
                            if (!cattleSnapshot.hasData ||
                                !trackerSnapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            List<Marker> markers = [];

                            // 1. Center Marker (Farm)
                            markers.add(
                              Marker(
                                point: center,
                                width: 15,
                                height: 15,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        blurRadius: 5,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );

                            // 2. Add Cattle Markers (Static/Manual)
                            if (cattleSnapshot.hasData) {
                              for (var doc in cattleSnapshot.data!.docs) {
                                final data = doc.data() as Map<String, dynamic>;
                                final lat = data['latitude'] as double?;
                                final lng = data['longitude'] as double?;
                                final status = data['status'] ?? 'Inside';
                                final name = data['name'] ?? 'Cattle';

                                // Check for valid coordinates (not null and not NaN)
                                if (lat != null &&
                                    lng != null &&
                                    !lat.isNaN &&
                                    !lng.isNaN &&
                                    lat >= -90 &&
                                    lat <= 90 &&
                                    lng >= -180 &&
                                    lng <= 180) {
                                  markers.add(
                                    Marker(
                                      point: LatLng(lat, lng),
                                      width: 45,
                                      height: 45,
                                      child: GestureDetector(
                                        onTap: () => _showCattleInfo(
                                          context,
                                          name,
                                          status,
                                          doc.id,
                                        ),
                                        child: _buildMarkerIcon(status),
                                      ),
                                    ),
                                  );
                                }
                              }
                            }

                            // 3. Add Live Tracker Markers (ST-901)
                            if (trackerSnapshot.hasData) {
                              for (var doc in trackerSnapshot.data!.docs) {
                                final data = doc.data() as Map<String, dynamic>;
                                final lat = data['latitude'] as double?;
                                final lng = data['longitude'] as double?;
                                final trackerId = doc.id;

                                // Check for valid coordinates (not null and not NaN)
                                if (lat != null &&
                                    lng != null &&
                                    !lat.isNaN &&
                                    !lng.isNaN &&
                                    lat >= -90 &&
                                    lat <= 90 &&
                                    lng >= -180 &&
                                    lng <= 180) {
                                  markers.add(
                                    Marker(
                                      point: LatLng(lat, lng),
                                      width: 50,
                                      height: 50,
                                      child: GestureDetector(
                                        onTap: () {
                                          _showCattleInfo(
                                            context,
                                            "Tracker $trackerId",
                                            "Live",
                                            trackerId,
                                          );
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.orange,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.3,
                                                ),
                                                blurRadius: 6,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.gps_fixed,
                                            color: Colors.white,
                                            size: 24,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              }
                            }

                            return FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                initialCenter: center,
                                initialZoom: 15.0,
                                maxZoom: 22.0,
                                interactionOptions: const InteractionOptions(
                                  flags: InteractiveFlag.all,
                                ),
                              ),
                              children: [
                                // Tile Layers
                                _isSatelliteView
                                    ? TileLayer(
                                        urlTemplate:
                                            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                                        userAgentPackageName:
                                            'com.example.cattle_tracker',
                                        maxNativeZoom: 18,
                                      )
                                    : TileLayer(
                                        urlTemplate:
                                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                        userAgentPackageName:
                                            'com.example.cattle_tracker',
                                        maxNativeZoom: 19,
                                      ),

                                // Geofence
                                CircleLayer(
                                  circles: [
                                    CircleMarker(
                                      point: center,
                                      radius: geofenceRadius,
                                      useRadiusInMeter: true,
                                      color: AppColors.sageGreen.withOpacity(
                                        0.2,
                                      ),
                                      borderColor: AppColors.darkGreen,
                                      borderStrokeWidth: 2,
                                    ),
                                  ],
                                ),

                                // Markers
                                MarkerLayer(markers: markers),
                              ],
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),

        // Map Control Buttons (Floating)
        if (userId != null)
          Positioned(
            right: 16,
            bottom: 16,
            child: Column(
              children: [
                // Zoom In
                _buildMapButton(
                  icon: Icons.add,
                  onPressed: () {
                    final currZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currZoom + 1,
                    );
                  },
                ),
                const SizedBox(height: 8),
                // Zoom Out
                _buildMapButton(
                  icon: Icons.remove,
                  onPressed: () {
                    final currZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currZoom - 1,
                    );
                  },
                ),
                const SizedBox(height: 8),
                // Reset Rotation
                _buildMapButton(
                  icon: Icons.explore_outlined,
                  onPressed: () {
                    _mapController.rotate(0);
                  },
                ),
                const SizedBox(height: 8),
                // Center Map
                _buildMapButton(
                  icon: Icons.my_location,
                  onPressed: () {
                    _mapController.move(center, 15.0);
                  },
                ),
              ],
            ),
          ),

        // Satellite Toggle
        if (userId != null)
          Positioned(
            right: 16,
            top: kToolbarHeight + 40,
            child: _buildMapButton(
              icon: _isSatelliteView ? Icons.map_outlined : Icons.layers,
              onPressed: () {
                setState(() {
                  _isSatelliteView = !_isSatelliteView;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _buildMarkerIcon(String status) {
    return Container(
      decoration: BoxDecoration(
        color: status == 'Inside' ? AppColors.cream : Colors.red.shade100,
        shape: BoxShape.circle,
        border: Border.all(
          color: status == 'Inside' ? AppColors.darkGreen : Colors.red,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.pets,
        color: status == 'Inside' ? AppColors.darkGreen : Colors.red,
        size: 22,
      ),
    );
  }

  Widget _buildMapButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.darkGreen, size: 24),
        onPressed: onPressed,
      ),
    );
  }

  void _showCattleInfo(
    BuildContext context,
    String name,
    String status,
    String id,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status == 'Inside'
                        ? AppColors.darkGreen.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: status == 'Inside'
                          ? AppColors.darkGreen
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                      // fix default style
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Device ID: $id',
              style: TextStyle(color: AppColors.darkText.withOpacity(0.6)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
