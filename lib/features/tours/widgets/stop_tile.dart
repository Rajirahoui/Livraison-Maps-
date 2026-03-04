import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/utils/helpers.dart';

// ═══════════════════════════════════════════════════════════════
// Stop Tile Widget - Ligne d'un arrêt dans la liste 
// ═══════════════════════════════════════════════════════════════

class StopTile extends StatelessWidget {
  final StopModel stop;
  final int index;
  final bool isLast;
  final bool tourInProgress;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;
  final VoidCallback? onNavigate;
  final VoidCallback? onDelete;

  const StopTile({
    super.key,
    required this.stop,
    required this.index,
    required this.isLast,
    this.tourInProgress = false,
    this.onTap,
    this.onComplete,
    this.onSkip,
    this.onNavigate,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getBorderColor(),
          width: stop.status == StopStatus.inProgress ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Numéro + icône statut
              _buildNumberBadge(),
              const SizedBox(width: 12),

              // Infos principales
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom / adresse
                    Text(
                      stop.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: stop.status == StopStatus.completed
                            ? kSecondaryText
                            : kOnSurfaceColor,
                        decoration: stop.status == StopStatus.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    // Adresse (si le nom est différent)
                    if (stop.customerName != null)
                      Text(
                        stop.address,
                        style: const TextStyle(color: kSecondaryText, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                    const SizedBox(height: 4),
                    // Tags : ETA, créneau, priorité
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (stop.estimatedArrival != null)
                          _buildTag(
                            'ETA ${formatTime(stop.estimatedArrival!)}',
                            kPrimaryColor,
                          ),
                        if (stop.hasTimeWindow)
                          _buildTag(
                            '${stop.timeWindowStart} - ${stop.timeWindowEnd}',
                            kAccentColor,
                          ),
                        if (stop.priority != StopPriority.medium)
                          _buildTag(
                            _priorityLabel(stop.priority),
                            _priorityColor(stop.priority),
                          ),
                        if (stop.distanceFromPreviousKm != null)
                          _buildTag(
                            formatDistance(stop.distanceFromPreviousKm!),
                            kSecondaryText,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Boutons d'action
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBadge() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: stop.status == StopStatus.completed
            ? Icon(Icons.check, size: 18, color: _getStatusColor())
            : stop.status == StopStatus.skipped
                ? Icon(Icons.skip_next, size: 18, color: _getStatusColor())
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(),
                      fontSize: 14,
                    ),
                  ),
      ),
    );
  }

  Widget _buildActions() {
    if (tourInProgress && stop.status == StopStatus.inProgress) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Naviguer
          IconButton(
            icon: const Icon(Icons.navigation, color: kPrimaryColor, size: 20),
            onPressed: onNavigate,
            tooltip: 'Naviguer',
          ),
          // Compléter
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: kSuccessColor, size: 20),
            onPressed: onComplete,
            tooltip: 'Terminé',
          ),
          // Skip
          IconButton(
            icon: const Icon(Icons.skip_next, color: kWarningColor, size: 20),
            onPressed: onSkip,
            tooltip: 'Passer',
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onNavigate != null)
          IconButton(
            icon: const Icon(Icons.navigation_outlined, color: kSecondaryText, size: 18),
            onPressed: onNavigate,
            tooltip: 'Naviguer',
          ),
        // Poignée de drag
        const Icon(Icons.drag_handle, color: kDividerColor, size: 20),
      ],
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }

  Color _getStatusColor() {
    switch (stop.status) {
      case StopStatus.completed:
        return kSuccessColor;
      case StopStatus.inProgress:
        return kPrimaryColor;
      case StopStatus.skipped:
        return kWarningColor;
      case StopStatus.failed:
        return kErrorColor;
      default:
        return kSecondaryText;
    }
  }

  Color _getBorderColor() {
    switch (stop.status) {
      case StopStatus.inProgress:
        return kPrimaryColor;
      case StopStatus.completed:
        return kSuccessColor.withOpacity(0.3);
      default:
        return Colors.grey.shade200;
    }
  }

  String _priorityLabel(StopPriority priority) {
    switch (priority) {
      case StopPriority.urgent:
        return 'Urgent';
      case StopPriority.high:
        return 'Haute';
      case StopPriority.low:
        return 'Basse';
      default:
        return '';
    }
  }

  Color _priorityColor(StopPriority priority) {
    switch (priority) {
      case StopPriority.urgent:
        return kErrorColor;
      case StopPriority.high:
        return kAccentColor;
      case StopPriority.low:
        return kSecondaryText;
      default:
        return kSecondaryText;
    }
  }
}
