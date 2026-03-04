// ═══════════════════════════════════════════════════════════════
// Constantes globales de l'application OptiRoute
// ═══════════════════════════════════════════════════════════════

class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'OptiRoute';
  static const String appVersion = '1.0.0';

  // RevenueCat API Keys (à remplacer par vos vraies clés)
  static const String revenueCatApiKeyAndroid = 'YOUR_REVENUECAT_ANDROID_KEY';
  static const String revenueCatApiKeyIOS = 'YOUR_REVENUECAT_IOS_KEY';

  // RevenueCat Entitlement IDs
  static const String entitlementLite = 'lite';
  static const String entitlementStandard = 'standard';

  // Google Maps API Key (à remplacer)
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // Limites par plan
  static const int freeMaxStopsPerTour = 10;
  static const int freeMaxActiveTours = 1;
  static const int liteMaxActiveTours = 5;

  // Vitesse moyenne estimée (km/h) pour calcul ETA
  static const double averageSpeedKmh = 35.0;

  // Durée de service par défaut (minutes)
  static const int defaultServiceDurationMinutes = 5;

  // Liens légaux / références
  static const String helpUrl =
      'https://help.spoke.com/en/collections/385293-circuit-for-individual-drivers';
  static const String productUpdatesUrl =
      'https://spoke.com/route-planner/product-updates';
  static const String termsUrl = 'https://spoke.com/terms';
  static const String privacyUrl = 'https://spoke.com/privacy';
}
