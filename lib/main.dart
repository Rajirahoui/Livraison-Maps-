import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/models/stop_model.dart';
import 'core/models/tour_model.dart';
import 'core/services/location_service.dart';
import 'features/billing/providers/billing_provider.dart';
import 'features/map/providers/map_provider.dart';
import 'features/tours/providers/tour_provider.dart';

// ═══════════════════════════════════════════════════════════════
// Point d'entrée principal – initialisation Hive, providers, app
// ═══════════════════════════════════════════════════════════════

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientation portrait uniquement
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // ── Hive ──
  await Hive.initFlutter();

  // Enregistrement des adapters (doit être fait avant d'ouvrir les box)
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(StopModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(StopPriorityAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(StopStatusAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(TourStatusAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(TourModelAdapter());
  }

  // Ouverture des box
  await Hive.openBox<TourModel>('tours');
  await Hive.openBox('settings');

  // ── Services ──
  final locationService = LocationService();
  final billingProvider = BillingProvider();

  // Initialisation RevenueCat
  await billingProvider.initialize();

  // ── Lancement ──
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: locationService),
        ChangeNotifierProvider(
          create: (_) => TourProvider()..loadTours(),
        ),
        ChangeNotifierProvider(create: (_) => MapProvider()),
        ChangeNotifierProvider.value(value: billingProvider),
      ],
      child: const OptiRouteApp(),
    ),
  );
}
