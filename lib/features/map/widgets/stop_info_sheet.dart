import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';

// ═══════════════════════════════════════════════════════════════
// Stop Info Sheet - Bottom sheet sur la carte pour le prochain arrêt
// Inspiré de OrderOnTheWay de Track-Mate
// ═══════════════════════════════════════════════════════════════

class StopInfoSheet extends StatelessWidget {
  final StopModel stop;
  final int index;
  final int totalStops;
  final VoidCallback? onNavigate;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;

  const StopInfoSheet({
    super.key,
    required this.stop,
    required this.index,
    required this.totalStops,
    this.onNavigate,
    this.onComplete,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: kCardShadow, blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Poignée
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: kDividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // Header : numéro + progression
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Arrêt $index/$totalStops',
                    style: const TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Spacer(),
                if (stop.estimatedArrival != null) ...[
                  const Icon(Icons.access_time, size: 16, color: kSecondaryText),
                  const SizedBox(width: 4),
                  Text(
                    'ETA ${formatTime(stop.estimatedArrival!)}',
                    style: const TextStyle(color: kSecondaryText, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),

          // Infos arrêt
          ListTile(
            leading: CircleAvatar(
              backgroundColor: kPrimaryColor.withOpacity(0.1),
              child: const Icon(Icons.location_on, color: kPrimaryColor),
            ),
            title: Text(
              stop.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              stop.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
            trailing: stop.distanceFromPreviousKm != null
                ? Text(
                    formatDistance(stop.distanceFromPreviousKm!),
                    style: const TextStyle(color: kSecondaryText, fontSize: 13),
                  )
                : null,
          ),

          // Tags
          if (stop.hasTimeWindow || stop.priority != StopPriority.medium || stop.packageInfo != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                children: [
                  if (stop.hasTimeWindow)
                    _tag('${stop.timeWindowStart} - ${stop.timeWindowEnd}', kAccentColor),
                  if (stop.priority == StopPriority.urgent)
                    _tag('URGENT', kErrorColor),
                  if (stop.priority == StopPriority.high)
                    _tag('Priorité haute', kAccentColor),
                  if (stop.packageInfo != null)
                    _tag(stop.packageInfo!, kSecondaryText),
                ],
              ),
            ),

          // Boutons d'action
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Naviguer (Google Maps)
                Expanded(
                  flex: 3,
                  child: CustomButton(
                    title: 'Naviguer',
                    icon: Icons.navigation,
                    color: kPrimaryColor,
                    onPressed: onNavigate,
                  ),
                ),
                const SizedBox(width: 8),

                // Livré
                Expanded(
                  flex: 3,
                  child: CustomButton(
                    title: 'Livré',
                    icon: Icons.check,
                    color: kSuccessColor,
                    onPressed: onComplete,
                  ),
                ),
                const SizedBox(width: 8),

                // Passer
                SizedBox(
                  width: 48,
                  child: Material(
                    color: kWarningColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onSkip,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Icon(Icons.skip_next, color: kWarningColor),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
}
