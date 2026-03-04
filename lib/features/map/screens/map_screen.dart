import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/services/location_service.dart';
import '../../tours/providers/tour_provider.dart';
import '../providers/map_provider.dart';
import '../widgets/stop_info_sheet.dart';

// ═══════════════════════════════════════════════════════════════
// Map Screen - Vue carte avec markers + polyline + navigation
// Inspiré de DeliveryMapScreen de Track-Mate
// ═══════════════════════════════════════════════════════════════

class MapScreen extends StatefulWidget {
  final String tourId;

  const MapScreen({super.key, required this.tourId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    // Construire les overlays au chargement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tour = context.read<TourProvider>().currentTour;
      if (tour != null) {
        context.read<MapProvider>().buildOverlaysForTour(tour);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<MapProvider, TourProvider>(
        builder: (context, mapProvider, tourProvider, _) {
          final tour = tourProvider.currentTour;
          if (tour == null) return const Center(child: Text('Tournée introuvable'));

          final locationService = context.watch<LocationService>();

          return Stack(
            children: [
              // Google Map
              GoogleMap(
                onMapCreated: (controller) {
                  mapProvider.setMapController(controller);
                  // Zoom sur tous les arrêts
                  Future.delayed(const Duration(milliseconds: 500), () {
                    mapProvider.fitAllStops(tour);
                  });
                },
                initialCameraPosition: CameraPosition(
                  target: locationService.currentLocation,
                  zoom: 12,
                ),
                markers: mapProvider.markers,
                polylines: mapProvider.polylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),

              // Top bar info
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                child: _buildTopBar(context, tour),
              ),

              // Boutons flottants
              Positioned(
                right: 16,
                bottom: tour.isInProgress ? 220 : 120,
                child: Column(
                  children: [
                    // Bouton recentrer
                    _buildFloatingButton(
                      Icons.my_location,
                      () {
                        mapProvider.moveToLocation(locationService.currentLocation, zoom: 15);
                      },
                    ),
                    const SizedBox(height: 8),
                    // Bouton voir tout
                    _buildFloatingButton(
                      Icons.zoom_out_map,
                      () => mapProvider.fitAllStops(tour),
                    ),
                  ],
                ),
              ),

              // Bottom sheet : prochain arrêt (si en cours)
              if (tour.isInProgress && tour.nextPendingStop != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: StopInfoSheet(
                    stop: tour.nextPendingStop!,
                    index: tour.stops.indexOf(tour.nextPendingStop!) + 1,
                    totalStops: tour.stopCount,
                    onNavigate: () => NavigationService.navigateToWithFallback(
                      latitude: tour.nextPendingStop!.latitude,
                      longitude: tour.nextPendingStop!.longitude,
                      label: tour.nextPendingStop!.displayName,
                    ),
                    onComplete: () {
                      tourProvider.completeStop(tour.nextPendingStop!.id);
                      mapProvider.buildOverlaysForTour(tour);
                    },
                    onSkip: () {
                      tourProvider.skipStop(tour.nextPendingStop!.id);
                      mapProvider.buildOverlaysForTour(tour);
                    },
                  ),
                ),

              // Banner tournée terminée
              if (tour.isCompleted)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildCompletionBanner(context),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, TourModel tour) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: kCardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: kOnSurfaceColor),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tour.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${tour.completedStopCount}/${tour.stopCount} arrêts'
                  '${tour.totalDistanceKm != null ? ' • ${formatDistance(tour.totalDistanceKm!)}' : ''}'
                  '${tour.totalDurationMinutes != null ? ' • ${formatDuration(tour.totalDurationMinutes!)}' : ''}',
                  style: const TextStyle(color: kSecondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
          if (tour.isInProgress)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: kAccentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${tour.completionPercentage.toInt()}%',
                style: const TextStyle(color: kAccentColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: const [BoxShadow(color: kCardShadow, blurRadius: 8, offset: Offset(0, 2))],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: kPrimaryColor, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: kCardShadow, blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: kSuccessColor, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Tournée terminée !',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bravo ! Tous les arrêts ont été traités.',
            style: TextStyle(color: kSecondaryText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Retour à l\'accueil', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
