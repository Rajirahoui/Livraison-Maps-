import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/utils/helpers.dart';

// ═══════════════════════════════════════════════════════════════
// Tour Card Widget - Carte résumée d'une tournée
// ═══════════════════════════════════════════════════════════════

class TourCard extends StatelessWidget {
  final TourModel tour;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TourCard({
    super.key,
    required this.tour,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre + Status + Menu
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tour.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kOnSurfaceColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tour.scheduledDate != null
                              ? formatDate(tour.scheduledDate!)
                              : formatDate(tour.createdAt),
                          style: const TextStyle(color: kSecondaryText, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(tour.status),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: kSecondaryText),
                      onPressed: onDelete,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Stats
              Row(
                children: [
                  _buildStat(Icons.pin_drop, '${tour.stopCount} arrêts'),
                  const SizedBox(width: 16),
                  if (tour.totalDistanceKm != null)
                    _buildStat(Icons.straighten, formatDistance(tour.totalDistanceKm!)),
                  if (tour.totalDistanceKm != null) const SizedBox(width: 16),
                  if (tour.totalDurationMinutes != null)
                    _buildStat(Icons.access_time, formatDuration(tour.totalDurationMinutes!)),
                ],
              ),
              // Barre de progression si en cours
              if (tour.isInProgress) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: tour.completionPercentage / 100,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(kSuccessColor),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${tour.completedStopCount}/${tour.stopCount} complétés',
                  style: const TextStyle(color: kSecondaryText, fontSize: 12),
                ),
              ],
              // Badge optimisé
              if (tour.isOptimized) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: kSuccessColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, size: 14, color: kSuccessColor),
                      SizedBox(width: 4),
                      Text('Optimisé', style: TextStyle(color: kSuccessColor, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: kSecondaryText),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: kSecondaryText, fontSize: 13)),
      ],
    );
  }

  Widget _buildStatusChip(TourStatus status) {
    Color color;
    String label;
    switch (status) {
      case TourStatus.draft:
        color = kSecondaryText;
        label = 'Brouillon';
        break;
      case TourStatus.optimized:
        color = kPrimaryColor;
        label = 'Prêt';
        break;
      case TourStatus.inProgress:
        color = kAccentColor;
        label = 'En cours';
        break;
      case TourStatus.completed:
        color = kSuccessColor;
        label = 'Terminé';
        break;
      case TourStatus.archived:
        color = kDividerColor;
        label = 'Archivé';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
