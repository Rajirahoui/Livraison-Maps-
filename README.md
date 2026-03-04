# OptiRoute - Planificateur d'itinéraires de livraison

Application Flutter de **planification et optimisation d'itinéraires de livraison**, 
inspirée de Spoke (ex-Circuit).

## Fonctionnalités MVP

- Création de tournées avec liste d'arrêts
- Ajout d'arrêts : adresse (autocomplete), import CSV, dictée vocale
- Optimisation d'ordre (Nearest Neighbor + 2-opt)
- Carte : markers, polylines, navigation vers Waze/Google Maps
- ETA par arrêt
- Par arrêt : créneau horaire, priorité, notes, infos colis, durée de service
- Abonnement : Free (10 arrêts), Lite, Standard

## Architecture

Clean Architecture + Feature-first avec Provider.

```
lib/
├── core/         # Constants, models, services, utils, widgets partagés
├── features/     # auth, tours, map, billing, settings
└── routes/       # Navigation (GoRouter)
```

## Plans tarifaires

| Fonctionnalité           | Free      | Lite      | Standard  |
|--------------------------|-----------|-----------|-----------|
| Arrêts / tournée         | 10        | Illimité  | Illimité  |
| Tournées actives         | 1         | 5         | Illimité  |
| Optimisation             | ✅ Basique | ✅ Basique | ✅ Avancée |
| Import CSV               | ❌        | ❌        | ✅        |
| Créneaux + Priorités     | ❌        | ✅        | ✅        |
| Export CSV                | ❌        | ❌        | ✅        |
| Dictée vocale            | ❌        | ✅        | ✅        |

## Références internes

- Spoke Help: https://help.spoke.com/en/collections/385293-circuit-for-individual-drivers
- Product updates: https://spoke.com/route-planner/product-updates
- Terms: https://spoke.com/terms
- Privacy: https://spoke.com/privacy

## Setup

```bash
flutter pub get
# Configurer votre clé API Google Maps dans:
# - android/app/src/main/AndroidManifest.xml
# - ios/Runner/AppDelegate.swift
# Configurer RevenueCat API key dans lib/core/constants/app_constants.dart
```
