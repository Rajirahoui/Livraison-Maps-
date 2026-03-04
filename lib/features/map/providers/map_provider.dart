import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/constants/colors.dart';

// ═══════════════════════════════════════════════════════════════
// Map Provider - Gestion de l'état de la carte
// Inspiré de DeliveryProvider de Track-Mate (overlays, animation)
// ═══════════════════════════════════════════════════════════════

class MapProvider extends ChangeNotifier {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  LatLng? _currentPosition;
  bool _isFollowingUser = true;

  // Getters
  GoogleMapController? get mapController => _mapController;
  Set<Marker> get markers => _markers;
  Set<Polyline> get polylines => _polylines;
  LatLng? get currentPosition => _currentPosition;
  bool get isFollowingUser => _isFollowingUser;

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  void setCurrentPosition(LatLng position) {
    _currentPosition = position;
    notifyListeners();
  }

  // ───── Construction des overlays ─────

  /// Construit les markers et polylines pour une tournée
  void buildOverlaysForTour(TourModel tour) {
    _markers.clear();
    _polylines.clear();

    if (tour.stops.isEmpty) {
      notifyListeners();
      return;
    }

    // Marker point de départ
    if (tour.startLatitude != null && tour.startLongitude != null) {
      _markers.add(Marker(
        markerId: const MarkerId('start'),
        position: LatLng(tour.startLatitude!, tour.startLongitude!),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Départ',
          snippet: tour.startAddress ?? 'Point de départ',
        ),
      ));
    }

    // Markers pour chaque arrêt
    for (int i = 0; i < tour.stops.length; i++) {
      final stop = tour.stops[i];
      _markers.add(Marker(
        markerId: MarkerId('stop_${stop.id}'),
        position: LatLng(stop.latitude, stop.longitude),
        icon: _getMarkerIcon(stop),
        infoWindow: InfoWindow(
          title: '${i + 1}. ${stop.displayName}',
          snippet: _getStopSnippet(stop),
        ),
      ));
    }

    // Polyline de l'itinéraire
    final routePoints = <LatLng>[];
    if (tour.startLatitude != null && tour.startLongitude != null) {
      routePoints.add(LatLng(tour.startLatitude!, tour.startLongitude!));
    }
    for (final stop in tour.stops) {
      routePoints.add(LatLng(stop.latitude, stop.longitude));
    }

    if (routePoints.length >= 2) {
      _polylines.add(Polyline(
        polylineId: const PolylineId('route'),
        points: routePoints,
        color: kRoutePolylineColor,
        width: 5,
        patterns: [PatternItem.dot, PatternItem.gap(10)],
      ));
    }

    notifyListeners();
  }

  BitmapDescriptor _getMarkerIcon(StopModel stop) {
    switch (stop.status) {
      case StopStatus.completed:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case StopStatus.inProgress:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
      case StopStatus.skipped:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
      case StopStatus.failed:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      default:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  String _getStopSnippet(StopModel stop) {
    final parts = <String>[];
    if (stop.hasTimeWindow) {
      parts.add('${stop.timeWindowStart} - ${stop.timeWindowEnd}');
    }
    if (stop.estimatedArrival != null) {
      parts.add('ETA: ${stop.estimatedArrival!.hour}:${stop.estimatedArrival!.minute.toString().padLeft(2, '0')}');
    }
    parts.add(stop.status.name);
    return parts.join(' | ');
  }

  // ───── Mouvements caméra ─────

  void moveToLocation(LatLng location, {double zoom = 14.0}) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(location, zoom),
    );
  }

  /// Zoom pour voir tous les arrêts
  void fitAllStops(TourModel tour) {
    if (tour.stops.isEmpty) return;

    double minLat = tour.stops.first.latitude;
    double maxLat = tour.stops.first.latitude;
    double minLng = tour.stops.first.longitude;
    double maxLng = tour.stops.first.longitude;

    for (final stop in tour.stops) {
      if (stop.latitude < minLat) minLat = stop.latitude;
      if (stop.latitude > maxLat) maxLat = stop.latitude;
      if (stop.longitude < minLng) minLng = stop.longitude;
      if (stop.longitude > maxLng) maxLng = stop.longitude;
    }

    // Inclure le point de départ
    if (tour.startLatitude != null && tour.startLongitude != null) {
      if (tour.startLatitude! < minLat) minLat = tour.startLatitude!;
      if (tour.startLatitude! > maxLat) maxLat = tour.startLatitude!;
      if (tour.startLongitude! < minLng) minLng = tour.startLongitude!;
      if (tour.startLongitude! > maxLng) maxLng = tour.startLongitude!;
    }

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        50.0,
      ),
    );
  }

  void toggleFollowUser() {
    _isFollowingUser = !_isFollowingUser;
    notifyListeners();
  }

  void clearOverlays() {
    _markers.clear();
    _polylines.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
