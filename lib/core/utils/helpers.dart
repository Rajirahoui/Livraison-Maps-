import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// Utilitaires globaux
// ═══════════════════════════════════════════════════════════════

enum SnackbarType { success, error, info }

void showAppSnackbar({
  required BuildContext context,
  required SnackbarType type,
  required String description,
  String? title,
}) {
  switch (type) {
    case SnackbarType.success:
      CherryToast.success(
        toastDuration: const Duration(milliseconds: 2500),
        height: 70,
        toastPosition: Position.top,
        shadowColor: Colors.white,
        animationType: AnimationType.fromTop,
        displayCloseButton: false,
        backgroundColor: Colors.green.withAlpha(40),
        description: Text(description, style: const TextStyle(color: Colors.green)),
        title: Text(
          title ?? 'Succès',
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
      ).show(context);
      break;
    case SnackbarType.error:
      CherryToast.error(
        toastDuration: const Duration(milliseconds: 3000),
        height: 70,
        toastPosition: Position.top,
        shadowColor: Colors.white,
        animationType: AnimationType.fromTop,
        displayCloseButton: false,
        backgroundColor: Colors.red.withAlpha(40),
        description: Text(description, style: const TextStyle(color: Colors.red)),
        title: Text(
          title ?? 'Erreur',
          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
      ).show(context);
      break;
    case SnackbarType.info:
      CherryToast.info(
        toastDuration: const Duration(milliseconds: 2500),
        height: 70,
        toastPosition: Position.top,
        shadowColor: Colors.white,
        animationType: AnimationType.fromTop,
        displayCloseButton: false,
        backgroundColor: Colors.blue.withAlpha(40),
        description: Text(description, style: const TextStyle(color: Colors.blue)),
        title: Text(
          title ?? 'Info',
          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ).show(context);
      break;
  }
}

/// Formate une durée en minutes en "Xh Ym"
String formatDuration(int totalMinutes) {
  if (totalMinutes < 60) return '${totalMinutes}min';
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}min';
}

/// Formate une distance en km avec 1 décimale
String formatDistance(double distanceKm) {
  if (distanceKm < 1) return '${(distanceKm * 1000).round()}m';
  return '${distanceKm.toStringAsFixed(1)} km';
}

/// Formate un DateTime en "HH:mm"
String formatTime(DateTime dateTime) {
  return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}

/// Formate un DateTime en "dd/MM/yyyy"
String formatDate(DateTime dateTime) {
  return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
}
