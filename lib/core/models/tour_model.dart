import 'package:hive/hive.dart';
import 'stop_model.dart';

part 'tour_model.g.dart';

// ═══════════════════════════════════════════════════════════════
// Modèle Tour (Tournée) - Une collection d'arrêts de livraison
// ═══════════════════════════════════════════════════════════════

@HiveType(typeId: 3)
enum TourStatus {
  @HiveField(0)
  draft,
  @HiveField(1)
  optimized,
  @HiveField(2)
  inProgress,
  @HiveField(3)
  completed,
  @HiveField(4)
  archived,
}

@HiveType(typeId: 4)
class TourModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  DateTime? scheduledDate;

  @HiveField(4)
  TourStatus status;

  @HiveField(5)
  List<StopModel> stops;

  @HiveField(6)
  double? startLatitude;

  @HiveField(7)
  double? startLongitude;

  @HiveField(8)
  String? startAddress;

  @HiveField(9)
  double? totalDistanceKm;

  @HiveField(10)
  int? totalDurationMinutes;

  @HiveField(11)
  bool isOptimized;

  @HiveField(12)
  DateTime? startedAt;

  @HiveField(13)
  DateTime? completedAt;

  @HiveField(14)
  String? notes;

  TourModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.scheduledDate,
    this.status = TourStatus.draft,
    List<StopModel>? stops,
    this.startLatitude,
    this.startLongitude,
    this.startAddress,
    this.totalDistanceKm,
    this.totalDurationMinutes,
    this.isOptimized = false,
    this.startedAt,
    this.completedAt,
    this.notes,
  }) : stops = stops ?? [];

  // ───── Getters utiles ─────

  int get stopCount => stops.length;
  int get completedStopCount =>
      stops.where((s) => s.status == StopStatus.completed).length;
  int get pendingStopCount =>
      stops.where((s) => s.status == StopStatus.pending).length;

  double get completionPercentage =>
      stopCount == 0 ? 0 : (completedStopCount / stopCount) * 100;

  bool get isEmpty => stops.isEmpty;
  bool get isCompleted => status == TourStatus.completed;
  bool get isInProgress => status == TourStatus.inProgress;

  /// ETA total estimé (somme des durées entre arrêts + temps de service)
  int get estimatedTotalMinutes {
    int total = 0;
    for (final stop in stops) {
      total += stop.serviceDurationMinutes;
      total += stop.durationFromPreviousMinutes ?? 0;
    }
    return total;
  }

  /// Distance totale estimée
  double get estimatedTotalDistanceKm {
    double total = 0;
    for (final stop in stops) {
      total += stop.distanceFromPreviousKm ?? 0;
    }
    return total;
  }

  /// Prochain arrêt à livrer
  StopModel? get nextPendingStop {
    try {
      return stops.firstWhere(
        (s) => s.status == StopStatus.pending || s.status == StopStatus.inProgress,
      );
    } catch (_) {
      return null;
    }
  }

  TourModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? scheduledDate,
    TourStatus? status,
    List<StopModel>? stops,
    double? startLatitude,
    double? startLongitude,
    String? startAddress,
    double? totalDistanceKm,
    int? totalDurationMinutes,
    bool? isOptimized,
    DateTime? startedAt,
    DateTime? completedAt,
    String? notes,
  }) {
    return TourModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      stops: stops ?? List.from(this.stops),
      startLatitude: startLatitude ?? this.startLatitude,
      startLongitude: startLongitude ?? this.startLongitude,
      startAddress: startAddress ?? this.startAddress,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      totalDurationMinutes: totalDurationMinutes ?? this.totalDurationMinutes,
      isOptimized: isOptimized ?? this.isOptimized,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() => 'Tour($id: $name, ${stops.length} arrêts, $status)';
}
