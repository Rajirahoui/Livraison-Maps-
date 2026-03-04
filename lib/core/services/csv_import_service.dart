import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/stop_model.dart';

// ═══════════════════════════════════════════════════════════════
// Service d'import CSV
// Formats supportés :
//   Adresse, Nom client, Téléphone, Notes, Infos colis, Priorité, Créneau début, Créneau fin
// Les colonnes optionnelles peuvent être absentes.
// Latitude/Longitude optionnels si l'adresse est fournie (géocodage séparé).
// ═══════════════════════════════════════════════════════════════

class CsvImportResult {
  final List<StopModel> stops;
  final List<String> errors;
  final int totalRows;
  final int successRows;

  CsvImportResult({
    required this.stops,
    required this.errors,
    required this.totalRows,
    required this.successRows,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get isEmpty => stops.isEmpty;
}

class CsvImportService {
  static const _uuid = Uuid();

  /// Ouvre un sélecteur de fichiers et importe le CSV
  static Future<CsvImportResult?> pickAndImportCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return null;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    return parseCsvContent(content);
  }

  /// Parse le contenu CSV en liste de StopModel
  static CsvImportResult parseCsvContent(String csvContent) {
    final List<StopModel> stops = [];
    final List<String> errors = [];

    try {
      final List<List<dynamic>> rows = const CsvToListConverter(
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(csvContent.trim());

      if (rows.isEmpty) {
        return CsvImportResult(stops: [], errors: ['Fichier vide'], totalRows: 0, successRows: 0);
      }

      // Détecter les en-têtes (première ligne)
      final headers = rows.first.map((h) => h.toString().toLowerCase().trim()).toList();
      final hasHeaders = _detectHeaders(headers);

      final dataRows = hasHeaders ? rows.skip(1).toList() : rows;
      final columnMap = hasHeaders ? _buildColumnMap(headers) : null;

      for (int i = 0; i < dataRows.length; i++) {
        final row = dataRows[i];
        final rowNum = hasHeaders ? i + 2 : i + 1;

        try {
          final stop = _parseRow(row, columnMap, i);
          if (stop != null) {
            stops.add(stop);
          } else {
            errors.add('Ligne $rowNum : adresse manquante ou invalide');
          }
        } catch (e) {
          errors.add('Ligne $rowNum : $e');
        }
      }

      return CsvImportResult(
        stops: stops,
        errors: errors,
        totalRows: dataRows.length,
        successRows: stops.length,
      );
    } catch (e) {
      return CsvImportResult(
        stops: [],
        errors: ['Erreur de parsing CSV : $e'],
        totalRows: 0,
        successRows: 0,
      );
    }
  }

  /// Détecte si la première ligne contient des en-têtes
  static bool _detectHeaders(List<String> row) {
    final knownHeaders = [
      'adresse', 'address', 'nom', 'name', 'telephone', 'phone',
      'notes', 'colis', 'package', 'priorite', 'priority',
      'latitude', 'lat', 'longitude', 'lng', 'lon',
      'creneau', 'time_window', 'client', 'customer',
    ];
    int matches = 0;
    for (final cell in row) {
      if (knownHeaders.any((h) => cell.contains(h))) matches++;
    }
    return matches >= 1;
  }

  /// Construit un mapping colonne → index à partir des en-têtes
  static Map<String, int> _buildColumnMap(List<String> headers) {
    final map = <String, int>{};
    for (int i = 0; i < headers.length; i++) {
      final h = headers[i];
      if (h.contains('adresse') || h.contains('address')) {
        map['address'] = i;
      } else if (h.contains('nom') || h.contains('name') || h.contains('client') || h.contains('customer')) {
        map['name'] = i;
      } else if (h.contains('telephone') || h.contains('phone') || h.contains('tel')) {
        map['phone'] = i;
      } else if (h.contains('note')) {
        map['notes'] = i;
      } else if (h.contains('colis') || h.contains('package')) {
        map['package'] = i;
      } else if (h.contains('priorite') || h.contains('priority')) {
        map['priority'] = i;
      } else if (h.contains('latitude') || h == 'lat') {
        map['lat'] = i;
      } else if (h.contains('longitude') || h == 'lng' || h == 'lon') {
        map['lng'] = i;
      } else if (h.contains('creneau_debut') || h.contains('time_start') || h.contains('window_start')) {
        map['timeStart'] = i;
      } else if (h.contains('creneau_fin') || h.contains('time_end') || h.contains('window_end')) {
        map['timeEnd'] = i;
      }
    }
    return map;
  }

  /// Parse une ligne CSV en StopModel
  static StopModel? _parseRow(List<dynamic> row, Map<String, int>? columnMap, int index) {
    String _getField(String key, int defaultIndex) {
      final idx = columnMap?[key] ?? defaultIndex;
      if (idx >= row.length) return '';
      return row[idx].toString().trim();
    }

    final address = _getField('address', 0);
    if (address.isEmpty) return null;

    final latStr = _getField('lat', -1);
    final lngStr = _getField('lng', -1);
    final lat = double.tryParse(latStr) ?? 0.0;
    final lng = double.tryParse(lngStr) ?? 0.0;

    final priorityStr = _getField('priority', -1).toLowerCase();
    StopPriority priority;
    switch (priorityStr) {
      case 'high':
      case 'haute':
      case 'élevée':
        priority = StopPriority.high;
        break;
      case 'urgent':
      case 'urgente':
        priority = StopPriority.urgent;
        break;
      case 'low':
      case 'basse':
      case 'faible':
        priority = StopPriority.low;
        break;
      default:
        priority = StopPriority.medium;
    }

    return StopModel(
      id: _uuid.v4(),
      address: address,
      latitude: lat,
      longitude: lng,
      customerName: _getField('name', 1).isEmpty ? null : _getField('name', 1),
      customerPhone: _getField('phone', 2).isEmpty ? null : _getField('phone', 2),
      notes: _getField('notes', 3).isEmpty ? null : _getField('notes', 3),
      packageInfo: _getField('package', 4).isEmpty ? null : _getField('package', 4),
      priority: priority,
      orderIndex: index,
      timeWindowStart: _getField('timeStart', -1).isEmpty ? null : _getField('timeStart', -1),
      timeWindowEnd: _getField('timeEnd', -1).isEmpty ? null : _getField('timeEnd', -1),
    );
  }

  /// Exporte une liste de stops en CSV
  static String exportToCsv(List<StopModel> stops) {
    final List<List<dynamic>> rows = [
      ['Adresse', 'Nom client', 'Téléphone', 'Notes', 'Infos colis', 'Priorité',
       'Créneau début', 'Créneau fin', 'Latitude', 'Longitude', 'Statut'],
    ];

    for (final stop in stops) {
      rows.add([
        stop.address,
        stop.customerName ?? '',
        stop.customerPhone ?? '',
        stop.notes ?? '',
        stop.packageInfo ?? '',
        stop.priority.name,
        stop.timeWindowStart ?? '',
        stop.timeWindowEnd ?? '',
        stop.latitude,
        stop.longitude,
        stop.status.name,
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }
}
