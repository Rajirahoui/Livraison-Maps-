import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../providers/billing_provider.dart';

// ═══════════════════════════════════════════════════════════════
// Paywall Screen - Comparatif Free / Lite / Standard
// ═══════════════════════════════════════════════════════════════

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSurfaceColor,
        elevation: 0,
        title: const Text('Choisissez votre plan', style: TextStyle(color: kOnSurfaceColor)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: kOnSurfaceColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<BillingProvider>().restorePurchases();
              showAppSnackbar(
                context: context,
                type: SnackbarType.info,
                description: 'Restauration des achats en cours...',
              );
            },
            child: const Text('Restaurer', style: TextStyle(color: kPrimaryColor)),
          ),
        ],
      ),
      body: Consumer<BillingProvider>(
        builder: (context, billing, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Toggle mensuel / annuel
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildToggle('Mensuel', !_isYearly, () => setState(() => _isYearly = false)),
                      _buildToggle('Annuel (-25%)', _isYearly, () => setState(() => _isYearly = true)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Plans
              for (final plan in SubscriptionPlans.allPlans)
                _buildPlanCard(plan, billing),
              
              const SizedBox(height: 24),

              // Tableau comparatif 
              _buildComparisonTable(),
              
              const SizedBox(height: 16),

              // Texte légal
              const Text(
                'L\'abonnement se renouvelle automatiquement. '
                'Vous pouvez annuler à tout moment depuis les paramètres de votre store.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kSecondaryText, fontSize: 11),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToggle(String text, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? kSurfaceColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? const [BoxShadow(color: kCardShadow, blurRadius: 4)]
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? kPrimaryColor : kSecondaryText,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(PlanFeatures plan, BillingProvider billing) {
    final isCurrent = billing.currentPlan == plan.plan;
    final isRecommended = plan.plan == SubscriptionPlan.standard;
    final price = _isYearly ? plan.priceYearly : plan.priceMonthly;
    final period = _isYearly ? '/an' : '/mois';

    Color planColor;
    switch (plan.plan) {
      case SubscriptionPlan.free:
        planColor = kFreePlanColor;
        break;
      case SubscriptionPlan.lite:
        planColor = kLitePlanColor;
        break;
      case SubscriptionPlan.standard:
        planColor = kStandardPlanColor;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRecommended ? kStandardPlanColor : (isCurrent ? kSuccessColor : Colors.grey.shade200),
          width: isRecommended || isCurrent ? 2 : 1,
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: planColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        plan.name,
                        style: TextStyle(color: planColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: kSuccessColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Actuel', style: TextStyle(color: kSuccessColor, fontSize: 11)),
                      ),
                    ],
                    const Spacer(),
                    if (price > 0)
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${price.toStringAsFixed(2)}€',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: planColor,
                              ),
                            ),
                            TextSpan(
                              text: period,
                              style: const TextStyle(color: kSecondaryText, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        'Gratuit',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: planColor),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(plan.description, style: const TextStyle(color: kSecondaryText, fontSize: 13)),
                const SizedBox(height: 12),
                // Features clés
                _featureItem(plan.isUnlimitedStops ? 'Arrêts illimités' : '${plan.maxStopsPerTour} arrêts/tournée', true),
                _featureItem(plan.isUnlimitedTours ? 'Tournées illimitées' : '${plan.maxActiveTours} tournée${plan.maxActiveTours > 1 ? 's' : ''}', true),
                _featureItem('Import CSV', plan.csvImport),
                _featureItem('Créneaux horaires', plan.timeWindows),
                _featureItem('Priorités', plan.priorities),
                _featureItem('Optimisation avancée', plan.advancedOptimization),
                _featureItem('Dictée vocale', plan.voiceInput),
                _featureItem('Export CSV', plan.csvExport),
                const SizedBox(height: 12),
                if (!isCurrent && plan.plan != SubscriptionPlan.free)
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: 'Choisir ${plan.name}',
                      color: planColor,
                      isLoading: billing.isLoading,
                      onPressed: () {
                        // TODO: Lancer l'achat via RevenueCat
                        showAppSnackbar(
                          context: context,
                          type: SnackbarType.info,
                          description: 'Configurez vos clés RevenueCat pour activer les achats',
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (isRecommended)
            Positioned(
              top: 0,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: const BoxDecoration(
                  color: kStandardPlanColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: const Text(
                  'Recommandé',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _featureItem(String text, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.cancel_outlined,
            size: 16,
            color: enabled ? kSuccessColor : kDividerColor,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: enabled ? kOnSurfaceColor : kDividerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonTable() {
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comparatif détaillé',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            children: [
              _tableRow('', 'Free', 'Lite', 'Std', isHeader: true),
              _tableRow('Arrêts', '10', '∞', '∞'),
              _tableRow('Tournées', '1', '5', '∞'),
              _tableRow('CSV Import', '✗', '✗', '✓'),
              _tableRow('Créneaux', '✗', '✓', '✓'),
              _tableRow('Priorités', '✗', '✓', '✓'),
              _tableRow('Optim. 2-opt', '✗', '✗', '✓'),
              _tableRow('Vocale', '✗', '✓', '✓'),
              _tableRow('Export', '✗', '✗', '✓'),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _tableRow(String label, String free, String lite, String std, {bool isHeader = false}) {
    final style = isHeader
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: kOnSurfaceColor)
        : const TextStyle(fontSize: 12, color: kSecondaryText);
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(label, style: style),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(free, textAlign: TextAlign.center, style: style),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(lite, textAlign: TextAlign.center, style: style),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(std, textAlign: TextAlign.center, style: style),
        ),
      ],
    );
  }
}
