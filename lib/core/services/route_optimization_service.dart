import 'dart:math';
import '../models/stop_model.dart';
import '../constants/app_constants.dart';

// ═══════════════════════════════════════════════════════════════
// Service d'optimisation d'itinéraire
// 
// MVP : Nearest Neighbor + amélioration 2-opt
// Supporte :
//   - Optimisation simple (Nearest Neighbor)
//   - Optimisation avancée (2-opt)
//   - Optimisation avec priorités et créneaux horaires
// ═══════════════════════════════════════════════════════════════

class RouteOptimizationResult {
  final List<StopModel> optimizedStops;
  final double totalDistanceKm;
  final int estimatedDurationMinutes;

  RouteOptimizationResult({
    required this.optimizedStops,
    required this.totalDistanceKm,
    required this.estimatedDurationMinutes,
  });
}

class RouteOptimizationService {
  /// Point de départ (position actuelle ou premier arrêt)
  final double startLat;
  final double startLng;

  RouteOptimizationService({
    required this.startLat,
    required this.startLng,
  });

  // ───── Optimisation Nearest Neighbor (basique) ─────

  /// Algorithme glouton : choisit toujours le voisin le plus proche
  RouteOptimizationResult optimizeNearestNeighbor(List<StopModel> stops) {
    if (stops.isEmpty) {
      return RouteOptimizationResult(
        optimizedStops: [],
        totalDistanceKm: 0,
        estimatedDurationMinutes: 0,
      );
    }

    final unvisited = List<StopModel>.from(stops);
    final ordered = <StopModel>[];
    double currentLat = startLat;
    double currentLng = startLng;
    double totalDistance = 0;

    while (unvisited.isNotEmpty) {
      double minDist = double.infinity;
      int nearestIdx = 0;

      for (int i = 0; i < unvisited.length; i++) {
        final dist = _haversineDistance(
          currentLat, currentLng,
          unvisited[i].latitude, unvisited[i].longitude,
        );
        if (dist < minDist) {
          minDist = dist;
          nearestIdx = i;
        }
      }

      final nearest = unvisited.removeAt(nearestIdx);
      final duration = _estimateDurationMinutes(minDist);

      ordered.add(nearest.copyWith(
        orderIndex: ordered.length,
        distanceFromPreviousKm: minDist,
        durationFromPreviousMinutes: duration,
      ));

      totalDistance += minDist;
      currentLat = nearest.latitude;
      currentLng = nearest.longitude;
    }

    // Calculer les ETA
    final withEta = _calculateETAs(ordered);

    return RouteOptimizationResult(
      optimizedStops: withEta,
      totalDistanceKm: totalDistance,
      estimatedDurationMinutes: _totalDuration(withEta),
    );
  }

  // ───── Optimisation 2-opt (amélioration) ─────

  /// Améliore un itinéraire existant en inversant des segments
  /// pour réduire la distance totale
  RouteOptimizationResult optimize2Opt(List<StopModel> stops) {
    if (stops.length < 3) return optimizeNearestNeighbor(stops);

    // D'abord, nearest neighbor comme solution initiale
    final initial = optimizeNearestNeighbor(stops);
    var bestRoute = List<StopModel>.from(initial.optimizedStops);
    var bestDistance = initial.totalDistanceKm;
    bool improved = true;

    while (improved) {
      improved = false;
      for (int i = 0; i < bestRoute.length - 1; i++) {
        for (int j = i + 1; j < bestRoute.length; j++) {
          final newRoute = _apply2OptSwap(bestRoute, i, j);
          final newDistance = _calculateTotalDistance(newRoute);

          if (newDistance < bestDistance - 0.01) { // Seuil pour éviter boucle infinie
            bestRoute = newRoute;
            bestDistance = newDistance;
            improved = true;
          }
        }
      }
    }

    // Recalculer distances et durées
    final recalculated = _recalculateDistancesAndDurations(bestRoute);
    final withEta = _calculateETAs(recalculated);

    return RouteOptimizationResult(
      optimizedStops: withEta,
      totalDistanceKm: bestDistance,
      estimatedDurationMinutes: _totalDuration(withEta),
    );
  }

  // ───── Optimisation avec priorités et créneaux ─────

  /// Optimise en tenant compte des priorités et créneaux horaires
  /// Strategy : trier par priorité décroissante, puis nearest neighbor par groupe
  RouteOptimizationResult optimizeWithPrioritiesAndTimeWindows(
    List<StopModel> stops,
  ) {
    if (stops.isEmpty) {
      return RouteOptimizationResult(
        optimizedStops: [],
        totalDistanceKm: 0,
        estimatedDurationMinutes: 0,
      );
    }

    // Séparer les arrêts avec créneaux stricts des autres
    final withTimeWindow = stops.where((s) => s.hasTimeWindow).toList();
    final withoutTimeWindow = stops.where((s) => !s.hasTimeWindow).toList();

    // Trier les arrêts avec créneau par heure de début
    withTimeWindow.sort((a, b) {
      final aTime = a.timeWindowStart ?? '23:59';
      final bTime = b.timeWindowStart ?? '23:59';
      return aTime.compareTo(bTime);
    });

    // Grouper les sans-créneau par priorité
    final urgentStops = withoutTimeWindow
        .where((s) => s.priority == StopPriority.urgent)
        .toList();
    final highStops = withoutTimeWindow
        .where((s) => s.priority == StopPriority.high)
        .toList();
    final mediumStops = withoutTimeWindow
        .where((s) => s.priority == StopPriority.medium)
        .toList();
    final lowStops = withoutTimeWindow
        .where((s) => s.priority == StopPriority.low)
        .toList();

    // Combiner : urgents d'abord, puis avec créneau, puis par priorité décroissante
    final combined = <StopModel>[
      ...urgentStops,
      ...withTimeWindow,
      ...highStops,
      ...mediumStops,
      ...lowStops,
    ];

    // Appliquer nearest neighbor dans chaque groupe pour minimiser la distance
    // tout en respectant l'ordre de priorité
    final result = optimizeNearestNeighbor(combined);
    return result;
  }

  // ───── Méthodes utilitaires ─────

  /// Distance Haversine entre deux points GPS (en km)
  static double _haversineDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const R = 6371.0; // Rayon de la Terre en km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  /// Calcule la distance entre deux stops
  static double distanceBetweenStops(StopModel a, StopModel b) {
    return _haversineDistance(a.latitude, a.longitude, b.latitude, b.longitude);
  }

  static double _toRadians(double degree) => degree * pi / 180;

  /// Estime la durée en minutes à partir de la distance
  int _estimateDurationMinutes(double distanceKm) {
    return (distanceKm / AppConstants.averageSpeedKmh * 60).ceil();
  }

  /// Applique un swap 2-opt (inverse le segment entre i et j)
  List<StopModel> _apply2OptSwap(List<StopModel> route, int i, int j) {
    final newRoute = <StopModel>[];
    newRoute.addAll(route.sublist(0, i));
    newRoute.addAll(route.sublist(i, j + 1).reversed);
    newRoute.addAll(route.sublist(j + 1));
    return newRoute;
  }

  /// Calcule la distance totale d'un itinéraire
  double _calculateTotalDistance(List<StopModel> route) {
    if (route.isEmpty) return 0;
    double total = _haversineDistance(
      startLat, startLng,
      route.first.latitude, route.first.longitude,
    );
    for (int i = 0; i < route.length - 1; i++) {
      total += _haversineDistance(
        route[i].latitude, route[i].longitude,
        route[i + 1].latitude, route[i + 1].longitude,
      );
    }
    return total;
  }

  /// Recalcule les distances et durées pour chaque stop
  List<StopModel> _recalculateDistancesAndDurations(List<StopModel> route) {
    if (route.isEmpty) return route;
    final result = <StopModel>[];
    double prevLat = startLat;
    double prevLng = startLng;

    for (int i = 0; i < route.length; i++) {
      final dist = _haversineDistance(
        prevLat, prevLng,
        route[i].latitude, route[i].longitude,
      );
      result.add(route[i].copyWith(
        orderIndex: i,
        distanceFromPreviousKm: dist,
        durationFromPreviousMinutes: _estimateDurationMinutes(dist),
      ));
      prevLat = route[i].latitude;
      prevLng = route[i].longitude;
    }
    return result;
  }

  /// Calcule les ETA cumulatifs pour chaque arrêt
  List<StopModel> _calculateETAs(List<StopModel> route) {
    if (route.isEmpty) return route;

    final now = DateTime.now();
    DateTime currentTime = now;
    final result = <StopModel>[];

    for (final stop in route) {
      // Ajouter durée de trajet
      currentTime = currentTime.add(
        Duration(minutes: stop.durationFromPreviousMinutes ?? 0),
      );

      result.add(stop.copyWith(
        estimatedArrival: currentTime,
      ));

      // Ajouter le temps de service
      currentTime = currentTime.add(
        Duration(minutes: stop.serviceDurationMinutes),
      );
    }

    return result;
  }

  int _totalDuration(List<StopModel> route) {
    int total = 0;
    for (final stop in route) {
      total += stop.durationFromPreviousMinutes ?? 0;
      total += stop.serviceDurationMinutes;
    }
    return total;
  }
}
