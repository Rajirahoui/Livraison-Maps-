import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/route_optimization_service.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../core/widgets/subscription_guard.dart';

// ═══════════════════════════════════════════════════════════════
// Tour Provider - Gestion de l'état des tournées
// Inspiré du DeliveryProvider de Track-Mate
// ═══════════════════════════════════════════════════════════════

class TourProvider extends ChangeNotifier {
  static const _uuid = Uuid();

  List<TourModel> _tours = [];
  TourModel? _currentTour;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isOptimizing = false;

  // Getters
  List<TourModel> get tours => _tours;
  TourModel? get currentTour => _currentTour;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isOptimizing => _isOptimizing;
  bool get hasError => _errorMessage.isNotEmpty;

  List<TourModel> get activeTours =>
      _tours.where((t) => t.status != TourStatus.archived && t.status != TourStatus.completed).toList();
  List<TourModel> get completedTours =>
      _tours.where((t) => t.status == TourStatus.completed).toList();

  // ───── Initialisation ─────

  Future<void> loadTours() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tours = LocalStorageService.getAllTours();
      _tours.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Erreur de chargement des tournées : $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ───── CRUD Tournées ─────

  /// Crée une nouvelle tournée
  Future<TourModel?> createTour({
    required String name,
    DateTime? scheduledDate,
    double? startLat,
    double? startLng,
    String? startAddress,
    String? notes,
    required SubscriptionPlan currentPlan,
  }) async {
    // Vérifier la limite de tournées
    final activeTourCount = LocalStorageService.getActiveTourCount();
    if (!SubscriptionCheck.canCreateTour(currentPlan, activeTourCount)) {
      _errorMessage = 'Limite de tournées atteinte pour votre plan. Passez au plan supérieur.';
      notifyListeners();
      return null;
    }

    final tour = TourModel(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
      scheduledDate: scheduledDate,
      startLatitude: startLat,
      startLongitude: startLng,
      startAddress: startAddress,
      notes: notes,
    );

    await LocalStorageService.saveTour(tour);
    _tours.insert(0, tour);
    _currentTour = tour;
    _errorMessage = '';
    notifyListeners();
    return tour;
  }

  /// Met à jour une tournée
  Future<void> updateTour(TourModel tour) async {
    await LocalStorageService.saveTour(tour);
    final index = _tours.indexWhere((t) => t.id == tour.id);
    if (index != -1) _tours[index] = tour;
    if (_currentTour?.id == tour.id) _currentTour = tour;
    notifyListeners();
  }

  /// Supprime une tournée
  Future<void> deleteTour(String tourId) async {
    await LocalStorageService.deleteTour(tourId);
    _tours.removeWhere((t) => t.id == tourId);
    if (_currentTour?.id == tourId) _currentTour = null;
    notifyListeners();
  }

  /// Sélectionne une tournée courante
  void selectTour(String tourId) {
    _currentTour = _tours.firstWhere(
      (t) => t.id == tourId,
      orElse: () => _tours.first,
    );
    notifyListeners();
  }

  // ───── CRUD Arrêts ─────

  /// Ajoute un arrêt à la tournée courante
  Future<bool> addStop(
    StopModel stop, {
    required SubscriptionPlan currentPlan,
  }) async {
    if (_currentTour == null) return false;

    // Vérifier la limite d'arrêts
    if (!SubscriptionCheck.canAddStop(currentPlan, _currentTour!.stopCount)) {
      _errorMessage =
          'Limite de ${SubscriptionPlans.fromPlan(currentPlan).maxStopsPerTour} arrêts atteinte. Passez au plan supérieur.';
      notifyListeners();
      return false;
    }

    final newStop = stop.copyWith(orderIndex: _currentTour!.stopCount);
    _currentTour!.stops.add(newStop);
    _currentTour!.isOptimized = false;
    await LocalStorageService.saveTour(_currentTour!);
    _errorMessage = '';
    notifyListeners();
    return true;
  }

  /// Ajoute plusieurs arrêts (import CSV)
  Future<int> addStops(
    List<StopModel> stops, {
    required SubscriptionPlan currentPlan,
  }) async {
    if (_currentTour == null) return 0;

    int added = 0;
    for (final stop in stops) {
      if (!SubscriptionCheck.canAddStop(currentPlan, _currentTour!.stopCount)) {
        break;
      }
      final newStop = stop.copyWith(orderIndex: _currentTour!.stopCount);
      _currentTour!.stops.add(newStop);
      added++;
    }

    if (added > 0) {
      _currentTour!.isOptimized = false;
      await LocalStorageService.saveTour(_currentTour!);
    }

    notifyListeners();
    return added;
  }

  /// Met à jour un arrêt
  Future<void> updateStop(StopModel stop) async {
    if (_currentTour == null) return;

    final index = _currentTour!.stops.indexWhere((s) => s.id == stop.id);
    if (index != -1) {
      _currentTour!.stops[index] = stop;
      await LocalStorageService.saveTour(_currentTour!);
      notifyListeners();
    }
  }

  /// Supprime un arrêt
  Future<void> removeStop(String stopId) async {
    if (_currentTour == null) return;

    _currentTour!.stops.removeWhere((s) => s.id == stopId);
    // Réindexer
    for (int i = 0; i < _currentTour!.stops.length; i++) {
      _currentTour!.stops[i] = _currentTour!.stops[i].copyWith(orderIndex: i);
    }
    _currentTour!.isOptimized = false;
    await LocalStorageService.saveTour(_currentTour!);
    notifyListeners();
  }

  /// Réordonne les arrêts (drag & drop)
  Future<void> reorderStops(int oldIndex, int newIndex) async {
    if (_currentTour == null) return;

    if (newIndex > oldIndex) newIndex--;
    final stop = _currentTour!.stops.removeAt(oldIndex);
    _currentTour!.stops.insert(newIndex, stop);

    // Réindexer
    for (int i = 0; i < _currentTour!.stops.length; i++) {
      _currentTour!.stops[i] = _currentTour!.stops[i].copyWith(orderIndex: i);
    }

    _currentTour!.isOptimized = false;
    await LocalStorageService.saveTour(_currentTour!);
    notifyListeners();
  }

  // ───── Optimisation ─────

  /// Optimise l'ordre des arrêts
  Future<void> optimizeRoute({
    required SubscriptionPlan currentPlan,
    double? startLat,
    double? startLng,
  }) async {
    if (_currentTour == null || _currentTour!.stops.isEmpty) return;

    _isOptimizing = true;
    notifyListeners();

    try {
      final optimizer = RouteOptimizationService(
        startLat: startLat ?? _currentTour!.startLatitude ?? 48.8566,
        startLng: startLng ?? _currentTour!.startLongitude ?? 2.3522,
      );

      RouteOptimizationResult result;

      if (SubscriptionCheck.canUseAdvancedOptimization(currentPlan)) {
        // Plan Standard : 2-opt + priorités/créneaux
        if (_currentTour!.stops.any((s) => s.hasTimeWindow || s.priority != StopPriority.medium)) {
          result = optimizer.optimizeWithPrioritiesAndTimeWindows(_currentTour!.stops);
        } else {
          result = optimizer.optimize2Opt(_currentTour!.stops);
        }
      } else {
        // Plan Free/Lite : Nearest Neighbor seulement
        result = optimizer.optimizeNearestNeighbor(_currentTour!.stops);
      }

      _currentTour!.stops = result.optimizedStops;
      _currentTour!.totalDistanceKm = result.totalDistanceKm;
      _currentTour!.totalDurationMinutes = result.estimatedDurationMinutes;
      _currentTour!.isOptimized = true;
      _currentTour!.status = TourStatus.optimized;

      await LocalStorageService.saveTour(_currentTour!);
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Erreur d\'optimisation : $e';
    }

    _isOptimizing = false;
    notifyListeners();
  }

  // ───── Gestion du statut de la tournée ─────

  /// Démarre une tournée
  Future<void> startTour() async {
    if (_currentTour == null) return;
    _currentTour!.status = TourStatus.inProgress;
    _currentTour!.startedAt = DateTime.now();

    // Marquer le premier arrêt comme en cours
    if (_currentTour!.stops.isNotEmpty) {
      _currentTour!.stops[0] = _currentTour!.stops[0].copyWith(
        status: StopStatus.inProgress,
      );
    }

    await LocalStorageService.saveTour(_currentTour!);
    notifyListeners();
  }

  /// Marque un arrêt comme terminé
  Future<void> completeStop(String stopId) async {
    if (_currentTour == null) return;

    final index = _currentTour!.stops.indexWhere((s) => s.id == stopId);
    if (index == -1) return;

    _currentTour!.stops[index] = _currentTour!.stops[index].copyWith(
      status: StopStatus.completed,
      completedAt: DateTime.now(),
    );

    // Marquer le prochain comme en cours
    if (index + 1 < _currentTour!.stops.length) {
      _currentTour!.stops[index + 1] = _currentTour!.stops[index + 1].copyWith(
        status: StopStatus.inProgress,
      );
    }

    // Vérifier si la tournée est terminée
    if (_currentTour!.stops.every((s) =>
        s.status == StopStatus.completed || s.status == StopStatus.skipped)) {
      _currentTour!.status = TourStatus.completed;
      _currentTour!.completedAt = DateTime.now();
    }

    await LocalStorageService.saveTour(_currentTour!);
    notifyListeners();
  }

  /// Skip un arrêt
  Future<void> skipStop(String stopId) async {
    if (_currentTour == null) return;

    final index = _currentTour!.stops.indexWhere((s) => s.id == stopId);
    if (index == -1) return;

    _currentTour!.stops[index] = _currentTour!.stops[index].copyWith(
      status: StopStatus.skipped,
    );

    // Marquer le prochain comme en cours
    if (index + 1 < _currentTour!.stops.length) {
      _currentTour!.stops[index + 1] = _currentTour!.stops[index + 1].copyWith(
        status: StopStatus.inProgress,
      );
    }

    await LocalStorageService.saveTour(_currentTour!);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
