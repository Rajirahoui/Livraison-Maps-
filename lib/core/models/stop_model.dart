import 'package:hive/hive.dart';

part 'stop_model.g.dart';

// ═══════════════════════════════════════════════════════════════
// Modèle Stop (Arrêt) - Un point de livraison dans une tournée
// ═══════════════════════════════════════════════════════════════

@HiveType(typeId: 1)
enum StopPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  urgent,
}

@HiveType(typeId: 2)
enum StopStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
  @HiveField(3)
  skipped,
  @HiveField(4)
  failed,
}

@HiveType(typeId: 0)
class StopModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String address;

  @HiveField(2)
  double latitude;

  @HiveField(3)
  double longitude;

  @HiveField(4)
  String? customerName;

  @HiveField(5)
  String? customerPhone;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  String? packageInfo; // Détails colis

  @HiveField(8)
  int orderIndex; // Position dans la tournée

  @HiveField(9)
  StopPriority priority;

  @HiveField(10)
  StopStatus status;

  @HiveField(11)
  int serviceDurationMinutes; // Temps de pause/service sur place

  @HiveField(12)
  String? timeWindowStart; // Créneau début (HH:mm)

  @HiveField(13)
  String? timeWindowEnd; // Créneau fin (HH:mm)

  @HiveField(14)
  DateTime? estimatedArrival; // ETA calculé

  @HiveField(15)
  double? distanceFromPreviousKm;

  @HiveField(16)
  int? durationFromPreviousMinutes;

  @HiveField(17)
  DateTime? completedAt;

  StopModel({
    required this.id,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.customerName,
    this.customerPhone,
    this.notes,
    this.packageInfo,
    this.orderIndex = 0,
    this.priority = StopPriority.medium,
    this.status = StopStatus.pending,
    this.serviceDurationMinutes = 5,
    this.timeWindowStart,
    this.timeWindowEnd,
    this.estimatedArrival,
    this.distanceFromPreviousKm,
    this.durationFromPreviousMinutes,
    this.completedAt,
  });

  StopModel copyWith({
    String? id,
    String? address,
    double? latitude,
    double? longitude,
    String? customerName,
    String? customerPhone,
    String? notes,
    String? packageInfo,
    int? orderIndex,
    StopPriority? priority,
    StopStatus? status,
    int? serviceDurationMinutes,
    String? timeWindowStart,
    String? timeWindowEnd,
    DateTime? estimatedArrival,
    double? distanceFromPreviousKm,
    int? durationFromPreviousMinutes,
    DateTime? completedAt,
  }) {
    return StopModel(
      id: id ?? this.id,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      notes: notes ?? this.notes,
      packageInfo: packageInfo ?? this.packageInfo,
      orderIndex: orderIndex ?? this.orderIndex,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      serviceDurationMinutes: serviceDurationMinutes ?? this.serviceDurationMinutes,
      timeWindowStart: timeWindowStart ?? this.timeWindowStart,
      timeWindowEnd: timeWindowEnd ?? this.timeWindowEnd,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      distanceFromPreviousKm: distanceFromPreviousKm ?? this.distanceFromPreviousKm,
      durationFromPreviousMinutes: durationFromPreviousMinutes ?? this.durationFromPreviousMinutes,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Vérifie si l'arrêt a un créneau horaire défini
  bool get hasTimeWindow => timeWindowStart != null && timeWindowEnd != null;

  /// Nom d'affichage (nom client ou adresse tronquée)
  String get displayName => customerName ?? _truncateAddress(address);

  String _truncateAddress(String addr) {
    if (addr.length <= 30) return addr;
    return '${addr.substring(0, 27)}...';
  }

  @override
  String toString() => 'Stop($id: $address [${priority.name}])';
}
