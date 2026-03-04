import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../core/utils/helpers.dart';
import '../../billing/providers/billing_provider.dart';

// ═══════════════════════════════════════════════════════════════
// Settings Screen - Paramètres de l'application
// ═══════════════════════════════════════════════════════════════

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Paramètres', style: TextStyle(color: kOnSurfaceColor)),
        backgroundColor: kSurfaceColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: kOnSurfaceColor),
      ),
      body: Consumer<BillingProvider>(
        builder: (context, billing, _) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              // ── Section Abonnement ──
              _SectionHeader(title: 'Abonnement'),
              _SettingsTile(
                icon: Icons.workspace_premium,
                iconColor: _planColor(billing.currentPlan),
                title: 'Plan actuel',
                subtitle: SubscriptionPlans.fromPlan(billing.currentPlan).name,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _planColor(billing.currentPlan).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    billing.isSubscriptionActive ? 'Actif' : 'Gratuit',
                    style: TextStyle(
                      color: _planColor(billing.currentPlan),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () => Navigator.pushNamed(context, '/paywall'),
              ),
              if (billing.isSubscriptionActive && billing.expirationDate != null)
                _SettingsTile(
                  icon: Icons.calendar_today,
                  iconColor: kSecondaryText,
                  title: 'Renouvellement',
                  subtitle: formatDate(billing.expirationDate!),
                ),
              _SettingsTile(
                icon: Icons.restore,
                iconColor: kPrimaryColor,
                title: 'Restaurer les achats',
                subtitle: 'Récupérer un abonnement existant',
                onTap: () async {
                  await billing.restorePurchases();
                  if (context.mounted) {
                    showAppSnackbar(
                      context: context,
                      type: SnackbarType.success,
                      description: 'Achats restaurés avec succès',
                    );
                  }
                },
              ),
              _SettingsTile(
                icon: Icons.star_rate_rounded,
                iconColor: kAccentColor,
                title: 'Passer au plan supérieur',
                subtitle: 'Débloquez plus de fonctionnalités',
                onTap: () => Navigator.pushNamed(context, '/paywall'),
              ),
              const _Divider(),

              // ── Section Général ──
              _SectionHeader(title: 'Général'),
              _SettingsTile(
                icon: Icons.language,
                iconColor: kPrimaryColor,
                title: 'Langue',
                subtitle: 'Français',
              ),
              _SettingsTile(
                icon: Icons.navigation,
                iconColor: kSuccessColor,
                title: 'App de navigation par défaut',
                subtitle: 'Google Maps',
                onTap: () {
                  _showNavigationPicker(context);
                },
              ),
              _SettingsTile(
                icon: Icons.speed,
                iconColor: kAccentColor,
                title: 'Vitesse moyenne estimée',
                subtitle: '35 km/h',
                onTap: () {
                  // TODO: Dialogue de modification
                },
              ),
              const _Divider(),

              // ── Section Données ──
              _SectionHeader(title: 'Données'),
              _SettingsTile(
                icon: Icons.download,
                iconColor: kPrimaryColor,
                title: 'Exporter les tournées (CSV)',
                subtitle: 'Sauvegardez toutes vos données',
                onTap: () {
                  showAppSnackbar(
                    context: context,
                    type: SnackbarType.info,
                    description: 'Export depuis le détail de chaque tournée',
                  );
                },
              ),
              _SettingsTile(
                icon: Icons.delete_sweep,
                iconColor: kErrorColor,
                title: 'Supprimer les tournées archivées',
                subtitle: 'Libérer de l\'espace',
                onTap: () {
                  _showDeleteConfirmation(context);
                },
              ),
              const _Divider(),

              // ── Section À propos ──
              _SectionHeader(title: 'À propos'),
              _SettingsTile(
                icon: Icons.info_outline,
                iconColor: kSecondaryText,
                title: 'Version',
                subtitle: '1.0.0 (build 1)',
              ),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: kSecondaryText,
                title: 'Politique de confidentialité',
                onTap: () {
                  // TODO: Ouvrir URL
                },
              ),
              _SettingsTile(
                icon: Icons.description_outlined,
                iconColor: kSecondaryText,
                title: 'Conditions d\'utilisation',
                onTap: () {
                  // TODO: Ouvrir URL
                },
              ),
              _SettingsTile(
                icon: Icons.email_outlined,
                iconColor: kSecondaryText,
                title: 'Nous contacter',
                subtitle: 'support@optiroute.app',
                onTap: () {
                  // TODO: Ouvrir mailto
                },
              ),
              const SizedBox(height: 32),
              // Logo / crédit
              Center(
                child: Column(
                  children: [
                    Icon(Icons.route, size: 32, color: kPrimaryColor.withOpacity(0.3)),
                    const SizedBox(height: 4),
                    Text(
                      'OptiRoute',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kPrimaryColor.withOpacity(0.3),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Planifiez. Optimisez. Livrez.',
                      style: TextStyle(fontSize: 11, color: kSecondaryText.withOpacity(0.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Color _planColor(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return kFreePlanColor;
      case SubscriptionPlan.lite:
        return kLitePlanColor;
      case SubscriptionPlan.standard:
        return kStandardPlanColor;
    }
  }

  void _showNavigationPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: kDividerColor, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Application de navigation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.map, color: kPrimaryColor),
              title: const Text('Google Maps'),
              trailing: const Icon(Icons.check, color: kSuccessColor),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.navigation, color: Colors.purple.shade400),
              title: const Text('Waze'),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer les archives ?'),
        content: const Text(
          'Cette action supprimera toutes les tournées archivées. '
          'Les tournées en cours ne seront pas affectées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Supprimer les tournées archivées
              Navigator.pop(context);
              showAppSnackbar(
                context: context,
                type: SnackbarType.success,
                description: 'Tournées archivées supprimées',
              );
            },
            child: const Text('Supprimer', style: TextStyle(color: kErrorColor)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Sub-widgets
// ═══════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: kSecondaryText,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 12, color: kSecondaryText)) : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: kSecondaryText) : null),
      onTap: onTap,
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Divider(color: kDividerColor),
    );
  }
}
