// ═══════════════════════════════════════════════════════════════
// Plans d'abonnement OptiRoute
// ═══════════════════════════════════════════════════════════════

enum SubscriptionPlan { free, lite, standard }

class PlanFeatures {
  final SubscriptionPlan plan;
  final String name;
  final String description;
  final double priceMonthly; // EUR
  final double priceYearly;  // EUR
  final int maxStopsPerTour;
  final int maxActiveTours;
  final bool csvImport;
  final bool csvExport;
  final bool timeWindows;      // Créneaux horaires
  final bool priorities;        // Niveaux de priorité
  final bool advancedOptimization; // 2-opt + groupes de priorité
  final bool voiceInput;        // Dictée vocale
  final String revenueCatProductIdMonthly;
  final String revenueCatProductIdYearly;

  const PlanFeatures({
    required this.plan,
    required this.name,
    required this.description,
    required this.priceMonthly,
    required this.priceYearly,
    required this.maxStopsPerTour,
    required this.maxActiveTours,
    required this.csvImport,
    required this.csvExport,
    required this.timeWindows,
    required this.priorities,
    required this.advancedOptimization,
    required this.voiceInput,
    this.revenueCatProductIdMonthly = '',
    this.revenueCatProductIdYearly = '',
  });

  bool get isUnlimitedStops => maxStopsPerTour == -1;
  bool get isUnlimitedTours => maxActiveTours == -1;
}

class SubscriptionPlans {
  SubscriptionPlans._();

  static const PlanFeatures free = PlanFeatures(
    plan: SubscriptionPlan.free,
    name: 'Free',
    description: 'Idéal pour découvrir l\'app',
    priceMonthly: 0,
    priceYearly: 0,
    maxStopsPerTour: 10,
    maxActiveTours: 1,
    csvImport: false,
    csvExport: false,
    timeWindows: false,
    priorities: false,
    advancedOptimization: false,
    voiceInput: false,
  );

  static const PlanFeatures lite = PlanFeatures(
    plan: SubscriptionPlan.lite,
    name: 'Lite',
    description: 'Pour les livreurs réguliers',
    priceMonthly: 9.99,
    priceYearly: 89.99,
    maxStopsPerTour: -1, // illimité
    maxActiveTours: 5,
    csvImport: false,
    csvExport: false,
    timeWindows: true,
    priorities: true,
    advancedOptimization: false,
    voiceInput: true,
    revenueCatProductIdMonthly: 'optiroute_lite_monthly',
    revenueCatProductIdYearly: 'optiroute_lite_yearly',
  );

  static const PlanFeatures standard = PlanFeatures(
    plan: SubscriptionPlan.standard,
    name: 'Standard',
    description: 'Toutes les fonctionnalités, sans limites',
    priceMonthly: 19.99,
    priceYearly: 179.99,
    maxStopsPerTour: -1,
    maxActiveTours: -1,
    csvImport: true,
    csvExport: true,
    timeWindows: true,
    priorities: true,
    advancedOptimization: true,
    voiceInput: true,
    revenueCatProductIdMonthly: 'optiroute_standard_monthly',
    revenueCatProductIdYearly: 'optiroute_standard_yearly',
  );

  static PlanFeatures fromPlan(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return free;
      case SubscriptionPlan.lite:
        return lite;
      case SubscriptionPlan.standard:
        return standard;
    }
  }

  static List<PlanFeatures> get allPlans => [free, lite, standard];
}
