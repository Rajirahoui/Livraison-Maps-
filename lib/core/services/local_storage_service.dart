import 'package:hive_flutter/hive_flutter.dart';
import '../models/stop_model.dart';
import '../models/tour_model.dart';

// ═══════════════════════════════════════════════════════════════
// Service de stockage local (Hive)
// Cache offline des tournées et arrêts
// ═══════════════════════════════════════════════════════════════

class LocalStorageService {
  static const String _tourBoxName = 'tours';
  static const String _settingsBoxName = 'settings';

  static late Box<TourModel> _tourBox;
  static late Box<dynamic> _settingsBox;

  /// Initialise Hive et enregistre les adaptateurs
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Enregistrer les adaptateurs
    Hive.registerAdapter(StopModelAdapter());
    Hive.registerAdapter(StopPriorityAdapter());
    Hive.registerAdapter(StopStatusAdapter());
    Hive.registerAdapter(TourModelAdapter());
    Hive.registerAdapter(TourStatusAdapter());

    // Ouvrir les boxes
    _tourBox = await Hive.openBox<TourModel>(_tourBoxName);
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
  }

  // ───── Tours CRUD ─────

  /// Récupère toutes les tournées
  static List<TourModel> getAllTours() {
    return _tourBox.values.toList();
  }

  /// Récupère une tournée par ID
  static TourModel? getTour(String id) {
    try {
      return _tourBox.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Sauvegarde une tournée (create ou update)
  static Future<void> saveTour(TourModel tour) async {
    await _tourBox.put(tour.id, tour);
  }

  /// Supprime une tournée
  static Future<void> deleteTour(String id) async {
    await _tourBox.delete(id);
  }

  /// Récupère les tournées actives (non archivées, non terminées)
  static List<TourModel> getActiveTours() {
    return _tourBox.values
        .where((t) =>
            t.status != TourStatus.archived &&
            t.status != TourStatus.completed)
        .toList();
  }

  /// Compte les tournées actives
  static int getActiveTourCount() {
    return getActiveTours().length;
  }

  // ───── Settings ─────

  static Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  /// Vérifie si l'onboarding a déjà été fait
  static bool get hasCompletedOnboarding {
    return _settingsBox.get('onboarding_completed', defaultValue: false) as bool;
  }

  static Future<void> completeOnboarding() async {
    await _settingsBox.put('onboarding_completed', true);
  }

  /// Ferme toutes les boxes
  static Future<void> close() async {
    await _tourBox.close();
    await _settingsBox.close();
  }
}
