import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════════
// Service de navigation externe (Waze / Google Maps)
// ═══════════════════════════════════════════════════════════════

enum NavigationApp { googleMaps, waze }

class NavigationService {
  /// Lance la navigation vers une destination avec l'app choisie
  static Future<bool> navigateTo({
    required double latitude,
    required double longitude,
    String? label,
    NavigationApp app = NavigationApp.googleMaps,
  }) async {
    final Uri uri;

    switch (app) {
      case NavigationApp.googleMaps:
        uri = Uri.parse(
          'google.navigation:q=$latitude,$longitude&mode=d',
        );
        // Fallback vers le web
        final fallbackUri = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
        );
        if (await canLaunchUrl(uri)) {
          return await launchUrl(uri);
        } else {
          return await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
        }

      case NavigationApp.waze:
        uri = Uri.parse(
          'https://waze.com/ul?ll=$latitude,$longitude&navigate=yes',
        );
        if (await canLaunchUrl(uri)) {
          return await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return false;
    }
  }

  /// Lance la navigation avec Google Maps par défaut, Waze en fallback
  static Future<bool> navigateToWithFallback({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    final success = await navigateTo(
      latitude: latitude,
      longitude: longitude,
      label: label,
      app: NavigationApp.googleMaps,
    );
    if (!success) {
      return navigateTo(
        latitude: latitude,
        longitude: longitude,
        label: label,
        app: NavigationApp.waze,
      );
    }
    return success;
  }

  /// Ouvre un lien dans le navigateur
  static Future<bool> openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
