import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/subscription_plans.dart';

// ═══════════════════════════════════════════════════════════════
// Subscription Guard Widget
// Bloque l'accès aux fonctionnalités premium selon le plan
// ═══════════════════════════════════════════════════════════════

class SubscriptionGuard extends StatelessWidget {
  final SubscriptionPlan currentPlan;
  final SubscriptionPlan requiredPlan;
  final Widget child;
  final Widget? lockedChild;
  final VoidCallback? onUpgradePressed;

  const SubscriptionGuard({
    super.key,
    required this.currentPlan,
    required this.requiredPlan,
    required this.child,
    this.lockedChild,
    this.onUpgradePressed,
  });

  bool get _isUnlocked {
    return currentPlan.index >= requiredPlan.index;
  }

  @override
  Widget build(BuildContext context) {
    if (_isUnlocked) return child;

    return lockedChild ?? _buildDefaultLockedWidget(context);
  }

  Widget _buildDefaultLockedWidget(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kDividerColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 32, color: kSecondaryText),
          const SizedBox(height: 8),
          Text(
            'Fonctionnalité ${SubscriptionPlans.fromPlan(requiredPlan).name}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: kOnSurfaceColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Passez au plan ${SubscriptionPlans.fromPlan(requiredPlan).name} pour débloquer',
            style: const TextStyle(fontSize: 12, color: kSecondaryText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onUpgradePressed,
            child: const Text('Voir les plans'),
          ),
        ],
      ),
    );
  }
}

/// Vérifie si une action est permise par le plan actuel
class SubscriptionCheck {
  /// Vérifie si l'ajout d'un stop est permis
  static bool canAddStop(SubscriptionPlan plan, int currentStopCount) {
    final features = SubscriptionPlans.fromPlan(plan);
    if (features.isUnlimitedStops) return true;
    return currentStopCount < features.maxStopsPerTour;
  }

  /// Vérifie si la création d'une tournée est permise
  static bool canCreateTour(SubscriptionPlan plan, int currentActiveTourCount) {
    final features = SubscriptionPlans.fromPlan(plan);
    if (features.isUnlimitedTours) return true;
    return currentActiveTourCount < features.maxActiveTours;
  }

  /// Vérifie si l'import CSV est permis
  static bool canImportCsv(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).csvImport;
  }

  /// Vérifie si l'export CSV est permis
  static bool canExportCsv(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).csvExport;
  }

  /// Vérifie si les créneaux horaires sont permis
  static bool canUseTimeWindows(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).timeWindows;
  }

  /// Vérifie si les priorités sont permises
  static bool canUsePriorities(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).priorities;
  }

  /// Vérifie si l'optimisation avancée est permise
  static bool canUseAdvancedOptimization(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).advancedOptimization;
  }

  /// Vérifie si la dictée vocale est permise
  static bool canUseVoiceInput(SubscriptionPlan plan) {
    return SubscriptionPlans.fromPlan(plan).voiceInput;
  }

  /// Nombre de stops restants avant la limite
  static int remainingStops(SubscriptionPlan plan, int currentStopCount) {
    final features = SubscriptionPlans.fromPlan(plan);
    if (features.isUnlimitedStops) return -1; // illimité
    return (features.maxStopsPerTour - currentStopCount).clamp(0, features.maxStopsPerTour);
  }
}
