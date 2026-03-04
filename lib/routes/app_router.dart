import 'package:flutter/material.dart';

import '../features/auth/screens/onboarding_screen.dart';
import '../features/billing/screens/paywall_screen.dart';
import '../features/map/screens/map_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/tours/screens/add_stop_screen.dart';
import '../features/tours/screens/create_tour_screen.dart';
import '../features/tours/screens/home_screen.dart';
import '../features/tours/screens/stop_detail_screen.dart';
import '../features/tours/screens/tour_detail_screen.dart';

// ═══════════════════════════════════════════════════════════════
// App Router – Gestion centralisée des routes (Named Routes)
// ═══════════════════════════════════════════════════════════════

class AppRouter {
  AppRouter._();

  // Noms des routes
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String createTour = '/create-tour';
  static const String tourDetail = '/tour-detail';
  static const String addStop = '/add-stop';
  static const String stopDetail = '/stop-detail';
  static const String mapView = '/map';
  static const String paywall = '/paywall';
  static const String settings = '/settings';

  /// Génère la route correspondant au [RouteSettings].
  /// Arguments attendus pour chaque route :
  ///   - tourDetail : { 'tourId': String }
  ///   - addStop    : { 'tourId': String }
  ///   - stopDetail : { 'tourId': String, 'stopId': String }
  ///   - mapView    : { 'tourId': String }
  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case onboarding:
        return _buildRoute(const OnboardingScreen(), routeSettings);


      case home:
        return _buildRoute(const HomeScreen(), routeSettings);

      case createTour:
        final createArgs = routeSettings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          CreateTourScreen(editTourId: createArgs?['editTourId'] as String?),
          routeSettings,
        );

      case tourDetail:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          TourDetailScreen(tourId: args['tourId'] as String),
          routeSettings,
        );

      case addStop:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          AddStopScreen(tourId: args['tourId'] as String),
          routeSettings,
        );

      case stopDetail:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          StopDetailScreen(
            tourId: args['tourId'] as String,
            stopId: args['stopId'] as String,
          ),
          routeSettings,
        );

      case mapView:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          MapScreen(tourId: args['tourId'] as String),
          routeSettings,
        );

      case paywall:
        return _buildRoute(const PaywallScreen(), routeSettings);

      case settings:
        return _buildRoute(const SettingsScreen(), routeSettings);

      default:
        return _buildRoute(
          Scaffold(
            body: Center(child: Text('Route "${routeSettings.name}" non trouvée')),
          ),
          routeSettings,
        );
    }
  }

  /// Construit un MaterialPageRoute standard.
  static MaterialPageRoute<dynamic> _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings,
    );
  }
}
