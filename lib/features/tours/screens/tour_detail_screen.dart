import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/services/navigation_service.dart';
import '../providers/tour_provider.dart';
import '../../billing/providers/billing_provider.dart';
import '../../map/providers/map_provider.dart';
import '../widgets/stop_tile.dart';
import '../../../core/services/location_service.dart';

// ═══════════════════════════════════════════════════════════════
// Tour Detail Screen - Détails d'une tournée + liste des arrêts
// ═══════════════════════════════════════════════════════════════

class TourDetailScreen extends StatelessWidget {
  final String tourId;

  const TourDetailScreen({super.key, required this.tourId});

  @override
  Widget build(BuildContext context) {
    return Consumer<TourProvider>(
      builder: (context, tourProvider, _) {
        final tour = tourProvider.currentTour;
        if (tour == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tournée introuvable')),
            body: const Center(child: Text('Cette tournée n\'existe plus.')),
          );
        }

        return Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            backgroundColor: kSurfaceColor,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tour.name, style: const TextStyle(color: kOnSurfaceColor, fontSize: 18)),
                if (tour.scheduledDate != null)
                  Text(
                    formatDate(tour.scheduledDate!),
                    style: const TextStyle(color: kSecondaryText, fontSize: 12),
                  ),
              ],
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: kOnSurfaceColor),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: kOnSurfaceColor),
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/create-tour',
                  arguments: {'editTourId': tour.id},
                ),
              ),
              IconButton(
                icon: const Icon(Icons.map_outlined, color: kPrimaryColor),
                onPressed: () {
                  context.read<MapProvider>().buildOverlaysForTour(tour);
                  Navigator.pushNamed(context, '/map', arguments: {'tourId': tour.id});
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Stats résumé
              _buildStatsBar(tour),

              // Boutons d'action
              _buildActionBar(context, tour, tourProvider),

              // Liste des arrêts (drag & drop)
              Expanded(
                child: tour.stops.isEmpty
                    ? _buildEmptyState(context)
                    : _buildStopsList(context, tour, tourProvider),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.pushNamed(context, '/add-stop', arguments: {'tourId': tour.id}),
            backgroundColor: kPrimaryColor,
            child: const Icon(Icons.add_location_alt, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildStatsBar(TourModel tour) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: kSurfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(Icons.pin_drop, '${tour.stopCount}', 'Arrêts'),
          if (tour.totalDistanceKm != null)
            _statItem(Icons.straighten, formatDistance(tour.totalDistanceKm!), 'Distance'),
          if (tour.totalDurationMinutes != null)
            _statItem(Icons.access_time, formatDuration(tour.totalDurationMinutes!), 'Durée'),
          if (tour.isInProgress)
            _statItem(Icons.check_circle, '${tour.completedStopCount}/${tour.stopCount}', 'Fait'),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: kPrimaryColor, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: kSecondaryText, fontSize: 11)),
      ],
    );
  }

  Widget _buildActionBar(BuildContext context, TourModel tour, TourProvider tourProvider) {
    final billing = context.watch<BillingProvider>();

    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Bouton Optimiser
          Expanded(
            child: CustomButton(
              title: 'Optimiser',
              icon: Icons.auto_fix_high,
              isLoading: tourProvider.isOptimizing,
              isOutlined: tour.isOptimized,
              color: tour.isOptimized ? kSuccessColor : kPrimaryColor,
              textColor: tour.isOptimized ? kSuccessColor : Colors.white,
              onPressed: tour.stops.length < 2
                  ? null
                  : () async {
                      final locationService = context.read<LocationService>();
                      await tourProvider.optimizeRoute(
                        currentPlan: billing.currentPlan,
                        startLat: locationService.currentLocation.latitude,
                        startLng: locationService.currentLocation.longitude,
                      );
                      showAppSnackbar(
                        context: context,
                        type: SnackbarType.success,
                        description: 'Itinéraire optimisé !',
                      );
                    },
            ),
          ),
          const SizedBox(width: 8),
          // Bouton Démarrer
          Expanded(
            child: CustomButton(
              title: tour.isInProgress ? 'Continuer' : 'Démarrer',
              icon: Icons.play_arrow,
              color: kAccentColor,
              onPressed: tour.stops.isEmpty
                  ? null
                  : () {
                      if (!tour.isInProgress) {
                        tourProvider.startTour();
                      }
                      context.read<MapProvider>().buildOverlaysForTour(tour);
                      Navigator.pushNamed(context, '/map', arguments: {'tourId': tour.id});
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_location_alt_outlined, size: 64, color: kDividerColor),
          const SizedBox(height: 16),
          const Text('Aucun arrêt', style: TextStyle(color: kSecondaryText, fontSize: 16)),
          const SizedBox(height: 8),
          const Text(
            'Ajoutez des arrêts pour commencer',
            style: TextStyle(color: kDividerColor, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStopsList(BuildContext context, TourModel tour, TourProvider tourProvider) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tour.stops.length,
      onReorder: (oldIndex, newIndex) => tourProvider.reorderStops(oldIndex, newIndex),
      itemBuilder: (context, index) {
        final stop = tour.stops[index];
        return StopTile(
          key: ValueKey(stop.id),
          stop: stop,
          index: index,
          isLast: index == tour.stops.length - 1,
          tourInProgress: tour.isInProgress,
          onTap: () => Navigator.pushNamed(
            context,
            '/stop-detail',
            arguments: {'tourId': tour.id, 'stopId': stop.id},
          ),
          onComplete: tour.isInProgress
              ? () => tourProvider.completeStop(stop.id)
              : null,
          onSkip: tour.isInProgress
              ? () => tourProvider.skipStop(stop.id)
              : null,
          onNavigate: () => NavigationService.navigateToWithFallback(
            latitude: stop.latitude,
            longitude: stop.longitude,
            label: stop.displayName,
          ),
          onDelete: () => tourProvider.removeStop(stop.id),
        );
      },
    );
  }
}
