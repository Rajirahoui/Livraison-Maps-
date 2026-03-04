import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/services/navigation_service.dart';
import '../providers/tour_provider.dart';

// ═══════════════════════════════════════════════════════════════
// Stop Detail Screen - Détails d'un arrêt
// ═══════════════════════════════════════════════════════════════

class StopDetailScreen extends StatelessWidget {
  final String tourId;
  final String stopId;

  const StopDetailScreen({super.key, required this.tourId, required this.stopId});

  @override
  Widget build(BuildContext context) {
    return Consumer<TourProvider>(
      builder: (context, tourProvider, _) {
        final tour = tourProvider.currentTour;
        StopModel? stopOrNull;
        try {
          stopOrNull = tour?.stops.firstWhere((s) => s.id == stopId);
        } catch (_) {
          stopOrNull = null;
        }

        if (stopOrNull == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Arrêt introuvable')),
            body: const Center(child: Text('Cet arrêt n\'existe plus.')),
          );
        }

        final stop = stopOrNull;
        final index = tour!.stops.indexOf(stop);

        return Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            backgroundColor: kSurfaceColor,
            elevation: 0,
            title: Text(
              'Arrêt ${index + 1}',
              style: const TextStyle(color: kOnSurfaceColor),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: kOnSurfaceColor),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: kErrorColor),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Supprimer l\'arrêt ?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Annuler'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Supprimer', style: TextStyle(color: kErrorColor)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    tourProvider.removeStop(stop.id);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Statut
              _buildStatusCard(stop),
              const SizedBox(height: 16),

              // Adresse + Coordonnées
              _buildInfoCard('Adresse', [
                _infoRow(Icons.location_on, stop.address),
                if (stop.latitude != 0 || stop.longitude != 0)
                  _infoRow(Icons.gps_fixed, '${stop.latitude.toStringAsFixed(5)}, ${stop.longitude.toStringAsFixed(5)}'),
              ]),
              const SizedBox(height: 12),

              // Client
              if (stop.customerName != null || stop.customerPhone != null)
                _buildInfoCard('Client', [
                  if (stop.customerName != null)
                    _infoRow(Icons.person, stop.customerName!),
                  if (stop.customerPhone != null)
                    _infoRow(Icons.phone, stop.customerPhone!),
                ]),
              if (stop.customerName != null || stop.customerPhone != null)
                const SizedBox(height: 12),

              // Timings
              _buildInfoCard('Horaires', [
                if (stop.estimatedArrival != null)
                  _infoRow(Icons.access_time, 'ETA : ${formatTime(stop.estimatedArrival!)}'),
                if (stop.hasTimeWindow)
                  _infoRow(Icons.schedule, 'Créneau : ${stop.timeWindowStart} - ${stop.timeWindowEnd}'),
                _infoRow(Icons.timer, 'Service : ${stop.serviceDurationMinutes} min'),
                if (stop.distanceFromPreviousKm != null)
                  _infoRow(Icons.straighten, 'Distance : ${formatDistance(stop.distanceFromPreviousKm!)}'),
                if (stop.durationFromPreviousMinutes != null)
                  _infoRow(Icons.drive_eta, 'Trajet : ${formatDuration(stop.durationFromPreviousMinutes!)}'),
              ]),
              const SizedBox(height: 12),

              // Détails livraison
              _buildInfoCard('Livraison', [
                _infoRow(Icons.flag, 'Priorité : ${_priorityLabel(stop.priority)}'),
                if (stop.packageInfo != null)
                  _infoRow(Icons.inventory_2, 'Colis : ${stop.packageInfo}'),
                if (stop.notes != null)
                  _infoRow(Icons.note, 'Notes : ${stop.notes}'),
              ]),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      title: 'Naviguer',
                      icon: Icons.navigation,
                      color: kPrimaryColor,
                      onPressed: () => NavigationService.navigateToWithFallback(
                        latitude: stop.latitude,
                        longitude: stop.longitude,
                        label: stop.displayName,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomButton(
                      title: 'Waze',
                      icon: Icons.directions_car,
                      color: const Color(0xFF33CCFF),
                      onPressed: () => NavigationService.navigateTo(
                        latitude: stop.latitude,
                        longitude: stop.longitude,
                        app: NavigationApp.waze,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (tour.isInProgress && stop.status == StopStatus.inProgress) ...[
                CustomButton(
                  title: 'Marquer comme livré',
                  icon: Icons.check_circle,
                  color: kSuccessColor,
                  width: double.infinity,
                  onPressed: () {
                    tourProvider.completeStop(stop.id);
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 8),
                CustomButton(
                  title: 'Passer cet arrêt',
                  icon: Icons.skip_next,
                  isOutlined: true,
                  color: kWarningColor,
                  width: double.infinity,
                  onPressed: () {
                    tourProvider.skipStop(stop.id);
                    Navigator.pop(context);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(StopModel stop) {
    Color color;
    String label;
    IconData icon;

    switch (stop.status) {
      case StopStatus.completed:
        color = kSuccessColor;
        label = 'Livré';
        icon = Icons.check_circle;
        break;
      case StopStatus.inProgress:
        color = kPrimaryColor;
        label = 'En cours';
        icon = Icons.local_shipping;
        break;
      case StopStatus.skipped:
        color = kWarningColor;
        label = 'Passé';
        icon = Icons.skip_next;
        break;
      case StopStatus.failed:
        color = kErrorColor;
        label = 'Échoué';
        icon = Icons.cancel;
        break;
      default:
        color = kSecondaryText;
        label = 'En attente';
        icon = Icons.hourglass_empty;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          if (stop.completedAt != null) ...[
            const Spacer(),
            Text(
              'à ${formatTime(stop.completedAt!)}',
              style: TextStyle(color: color, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kSecondaryText),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  String _priorityLabel(StopPriority priority) {
    switch (priority) {
      case StopPriority.urgent:
        return 'Urgente';
      case StopPriority.high:
        return 'Haute';
      case StopPriority.medium:
        return 'Moyenne';
      case StopPriority.low:
        return 'Basse';
    }
  }
}
