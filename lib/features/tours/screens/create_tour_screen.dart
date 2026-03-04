import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/csv_import_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/subscription_guard.dart';
import '../providers/tour_provider.dart';
import '../../billing/providers/billing_provider.dart';
import '../../../core/services/location_service.dart';

// ═══════════════════════════════════════════════════════════════
// Create Tour Screen - Création / édition de tournée
// ═══════════════════════════════════════════════════════════════

class CreateTourScreen extends StatefulWidget {
  final String? editTourId;

  const CreateTourScreen({super.key, this.editTourId});

  @override
  State<CreateTourScreen> createState() => _CreateTourScreenState();
}

class _CreateTourScreenState extends State<CreateTourScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _scheduledDate;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.editTourId != null) {
      _isEditing = true;
      final tour = context.read<TourProvider>().currentTour;
      if (tour != null) {
        _nameController.text = tour.name;
        _notesController.text = tour.notes ?? '';
        _scheduledDate = tour.scheduledDate;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSurfaceColor,
        elevation: 0,
        title: Text(
          _isEditing ? 'Modifier la tournée' : 'Nouvelle tournée',
          style: const TextStyle(color: kOnSurfaceColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kOnSurfaceColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nom de la tournée
            _buildSection(
              'Informations',
              [
                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration('Nom de la tournée', Icons.route),
                  validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: _inputDecoration('Notes (optionnel)', Icons.note),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                // Date programmée
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: _inputDecoration('Date', Icons.calendar_today),
                    child: Text(
                      _scheduledDate != null
                          ? formatDate(_scheduledDate!)
                          : 'Choisir une date (optionnel)',
                      style: TextStyle(
                        color: _scheduledDate != null ? kOnSurfaceColor : kSecondaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Actions rapides
            _buildSection(
              'Ajouter des arrêts',
              [
                // Bouton ajout adresse
                _buildActionTile(
                  Icons.search,
                  'Rechercher une adresse',
                  'Saisie manuelle avec autocomplétion',
                  () => _navigateToAddStop(context),
                ),
                const Divider(height: 1),

                // Import CSV
                Consumer<BillingProvider>(
                  builder: (context, billing, _) {
                    final canImport = SubscriptionCheck.canImportCsv(billing.currentPlan);
                    return _buildActionTile(
                      Icons.upload_file,
                      'Importer un CSV',
                      canImport
                          ? 'Depuis Google Sheets ou fichier local'
                          : 'Disponible avec le plan Standard',
                      canImport
                          ? () => _importCsv(context)
                          : () => Navigator.pushNamed(context, '/paywall'),
                      locked: !canImport,
                    );
                  },
                ),
                const Divider(height: 1),

                // Dictée vocale
                Consumer<BillingProvider>(
                  builder: (context, billing, _) {
                    final canVoice = SubscriptionCheck.canUseVoiceInput(billing.currentPlan);
                    return _buildActionTile(
                      Icons.mic,
                      'Dictée vocale',
                      canVoice
                          ? 'Ajoutez des adresses par la voix'
                          : 'Disponible à partir du plan Lite',
                      canVoice
                          ? () => _startVoiceInput(context)
                          : () => Navigator.pushNamed(context, '/paywall'),
                      locked: !canVoice,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Bouton créer
            CustomButton(
              title: _isEditing ? 'Enregistrer' : 'Créer la tournée',
              icon: _isEditing ? Icons.save : Icons.add,
              width: double.infinity,
              onPressed: () => _saveTour(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: kOnSurfaceColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: kSurfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool locked = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: locked ? Colors.grey.shade200 : kPrimaryColor.withOpacity(0.1),
        child: Icon(icon, color: locked ? kSecondaryText : kPrimaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: locked ? kSecondaryText : kOnSurfaceColor,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: locked
          ? const Icon(Icons.lock_outline, color: kSecondaryText, size: 18)
          : const Icon(Icons.chevron_right, color: kSecondaryText),
      onTap: onTap,
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: kPrimaryColor),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _scheduledDate = date);
  }

  void _navigateToAddStop(BuildContext context) {
    // Sauvegarder d'abord si nouvelle tournée
    if (!_isEditing && _nameController.text.isNotEmpty) {
      _saveTour(context, navigateToAddStop: true);
    } else if (_isEditing) {
      final tourProvider = context.read<TourProvider>();
      Navigator.pushNamed(context, '/add-stop', arguments: {'tourId': tourProvider.currentTour!.id});
    } else {
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: 'Veuillez d\'abord nommer la tournée',
      );
    }
  }

  Future<void> _importCsv(BuildContext context) async {
    final result = await CsvImportService.pickAndImportCsv();
    if (result == null) return;

    if (result.isEmpty) {
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: 'Aucun arrêt trouvé dans le fichier CSV',
      );
      return;
    }

    // S'assurer qu'on a une tournée
    if (!_isEditing) {
      await _saveTour(context, navigateToAddStop: false);
    }

    final billing = context.read<BillingProvider>();
    final added = await context.read<TourProvider>().addStops(
      result.stops,
      currentPlan: billing.currentPlan,
    );

    showAppSnackbar(
      context: context,
      type: result.hasErrors ? SnackbarType.info : SnackbarType.success,
      description: '$added arrêts importés${result.hasErrors ? ' (${result.errors.length} erreurs)' : ''}',
    );
  }

  void _startVoiceInput(BuildContext context) {
    // TODO: Implémenter la dictée vocale (MVP+)
    showAppSnackbar(
      context: context,
      type: SnackbarType.info,
      description: 'Dictée vocale bientôt disponible',
    );
  }

  Future<void> _saveTour(BuildContext context, {bool navigateToAddStop = false}) async {
    if (!_formKey.currentState!.validate()) return;

    final billing = context.read<BillingProvider>();
    final tourProvider = context.read<TourProvider>();

    if (_isEditing) {
      final tour = tourProvider.currentTour!;
      tour.name = _nameController.text;
      tour.notes = _notesController.text.isEmpty ? null : _notesController.text;
      tour.scheduledDate = _scheduledDate;
      await tourProvider.updateTour(tour);

      if (!navigateToAddStop) {
        Navigator.pop(context);
        showAppSnackbar(context: context, type: SnackbarType.success, description: 'Tournée mise à jour');
      }
    } else {
      final locationService = context.read<LocationService>();
      final tour = await tourProvider.createTour(
        name: _nameController.text,
        scheduledDate: _scheduledDate,
        startLat: locationService.currentLocation.latitude,
        startLng: locationService.currentLocation.longitude,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        currentPlan: billing.currentPlan,
      );

      if (tour == null && tourProvider.hasError) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: tourProvider.errorMessage,
        );
        return;
      }

      if (navigateToAddStop) {
        Navigator.pushReplacementNamed(context, '/tour-detail', arguments: {'tourId': tour!.id});
      } else {
        Navigator.pop(context);
        showAppSnackbar(context: context, type: SnackbarType.success, description: 'Tournée créée');
      }
    }
  }
}
