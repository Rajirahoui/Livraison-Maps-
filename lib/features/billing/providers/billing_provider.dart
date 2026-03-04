import 'dart:io';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/subscription_plans.dart';

// ═══════════════════════════════════════════════════════════════
// Billing Provider - Gestion des abonnements via RevenueCat
//
// Choix RevenueCat plutôt que in_app_purchase natif :
//   - Multi-platform (iOS + Android) avec une seule API
//   - Dashboard analytics intégré
//   - Gestion automatique des recettes/remboursements
//   - Webhooks serveur si besoin futur
//   - Beaucoup plus simple à maintenir pour un MVP
// ═══════════════════════════════════════════════════════════════

class BillingProvider extends ChangeNotifier {
  SubscriptionPlan _currentPlan = SubscriptionPlan.free;
  bool _isLoading = false;
  String _errorMessage = '';
  List<Package> _availablePackages = [];
  CustomerInfo? _customerInfo;
  bool _isInitialized = false;

  // Getters
  SubscriptionPlan get currentPlan => _currentPlan;
  PlanFeatures get currentPlanFeatures => SubscriptionPlans.fromPlan(_currentPlan);
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;
  List<Package> get availablePackages => _availablePackages;
  CustomerInfo? get customerInfo => _customerInfo;
  bool get isPremium => _currentPlan != SubscriptionPlan.free;

  // ───── Initialisation ─────

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final apiKey = Platform.isIOS
          ? AppConstants.revenueCatApiKeyIOS
          : AppConstants.revenueCatApiKeyAndroid;

      // Ne pas initialiser si les clés ne sont pas configurées
      if (apiKey.startsWith('YOUR_')) {
        print('[BillingProvider] RevenueCat non configuré (clé par défaut). Mode Free forcé.');
        _currentPlan = SubscriptionPlan.free;
        _isInitialized = true;
        notifyListeners();
        return;
      }

      await Purchases.configure(
        PurchasesConfiguration(apiKey),
      );

      await _refreshCustomerInfo();
      await _loadOfferings();
      _isInitialized = true;
    } catch (e) {
      _errorMessage = 'Erreur d\'initialisation billing : $e';
      print('[BillingProvider] Init error: $e');
    }
    notifyListeners();
  }

  // ───── Vérification du plan ─────

  Future<void> _refreshCustomerInfo() async {
    try {
      _customerInfo = await Purchases.getCustomerInfo();
      _currentPlan = _determinePlan(_customerInfo!);
    } catch (e) {
      print('[BillingProvider] Error refreshing customer info: $e');
    }
  }

  SubscriptionPlan _determinePlan(CustomerInfo info) {
    if (info.entitlements.active.containsKey(AppConstants.entitlementStandard)) {
      return SubscriptionPlan.standard;
    }
    if (info.entitlements.active.containsKey(AppConstants.entitlementLite)) {
      return SubscriptionPlan.lite;
    }
    return SubscriptionPlan.free;
  }

  // ───── Offres disponibles ─────

  Future<void> _loadOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      if (offerings.current != null) {
        _availablePackages = offerings.current!.availablePackages;
      }
    } catch (e) {
      print('[BillingProvider] Error loading offerings: $e');
    }
  }

  // ───── Achat ─────

  Future<bool> purchasePackage(Package package) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await Purchases.purchasePackage(package);
      _customerInfo = result;
      _currentPlan = _determinePlan(result);
      _isLoading = false;
      notifyListeners();
      return true;
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        _errorMessage = 'Achat annulé';
      } else {
        _errorMessage = 'Erreur d\'achat : $e';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Erreur inattendue : $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ───── Restaurer les achats ─────

  Future<bool> restorePurchases() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final info = await Purchases.restorePurchases();
      _customerInfo = info;
      _currentPlan = _determinePlan(info);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur de restauration : $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ───── États d'abonnement ─────

  /// Vérifie si l'abonnement est actif
  bool get isSubscriptionActive {
    if (_customerInfo == null) return false;
    return _customerInfo!.entitlements.active.isNotEmpty;
  }

  /// Vérifie si en période d'essai
  bool get isInTrial {
    if (_customerInfo == null) return false;
    for (final entry in _customerInfo!.entitlements.active.entries) {
      if (entry.value.periodType == PeriodType.trial) return true;
    }
    return false;
  }

  /// Date d'expiration
  DateTime? get expirationDate {
    if (_customerInfo == null) return null;
    for (final entry in _customerInfo!.entitlements.active.entries) {
      if (entry.value.expirationDate != null) {
        return DateTime.parse(entry.value.expirationDate!);
      }
    }
    return null;
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
