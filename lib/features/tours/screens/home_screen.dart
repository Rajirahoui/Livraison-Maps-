import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../core/models/tour_model.dart';
import '../../../core/utils/helpers.dart';
import '../providers/tour_provider.dart';
import '../../billing/providers/billing_provider.dart';
import '../widgets/tour_card.dart';

// ═══════════════════════════════════════════════════════════════
// Home Screen - Liste des tournées
// ═══════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Charger les tournées au démarrage
    Future.microtask(() {
      context.read<TourProvider>().loadTours();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSurfaceColor,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.route, color: kPrimaryColor, size: 28),
            SizedBox(width: 8),
            Text(
              'OptiRoute',
              style: TextStyle(
                color: kOnSurfaceColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          // Badge plan actuel
          Consumer<BillingProvider>(
            builder: (context, billing, _) {
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/paywall'),
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPlanColor(billing.currentPlan).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    billing.currentPlanFeatures.name,
                    style: TextStyle(
                      color: _getPlanColor(billing.currentPlan),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: kOnSurfaceColor),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: kPrimaryColor,
          unselectedLabelColor: kSecondaryText,
          indicatorColor: kPrimaryColor,
          tabs: const [
            Tab(text: 'En cours'),
            Tab(text: 'Terminées'),
          ],
        ),
      ),
      body: Consumer<TourProvider>(
        builder: (context, tourProvider, _) {
          if (tourProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTourList(tourProvider.activeTours, isEmpty: 'Aucune tournée en cours'),
              _buildTourList(tourProvider.completedTours, isEmpty: 'Aucune tournée terminée'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create-tour'),
        backgroundColor: kPrimaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouvelle tournée', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildTourList(List<TourModel> tours, {required String isEmpty}) {
    if (tours.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.route_outlined, size: 64, color: kDividerColor),
            const SizedBox(height: 16),
            Text(isEmpty, style: const TextStyle(color: kSecondaryText, fontSize: 16)),
            const SizedBox(height: 8),
            const Text(
              'Appuyez sur + pour créer une tournée',
              style: TextStyle(color: kDividerColor, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tours.length,
      itemBuilder: (context, index) {
        final tour = tours[index];
        return TourCard(
          tour: tour,
          onTap: () {
            context.read<TourProvider>().selectTour(tour.id);
            Navigator.pushNamed(context, '/tour-detail', arguments: {'tourId': tour.id});
          },
          onDelete: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Supprimer la tournée ?'),
                content: Text('Voulez-vous supprimer "${tour.name}" ?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Annuler'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Supprimer', style: TextStyle(color: kErrorColor)),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              context.read<TourProvider>().deleteTour(tour.id);
              showAppSnackbar(
                context: context,
                type: SnackbarType.success,
                description: 'Tournée supprimée',
              );
            }
          },
        );
      },
    );
  }

  Color _getPlanColor(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return kFreePlanColor;
      case SubscriptionPlan.lite:
        return kLitePlanColor;
      case SubscriptionPlan.standard:
        return kStandardPlanColor;
    }
  }
}
