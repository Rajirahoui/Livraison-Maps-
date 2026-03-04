import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/colors.dart';
import '../../../core/models/stop_model.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/subscription_guard.dart';
import '../providers/tour_provider.dart';
import '../../billing/providers/billing_provider.dart';

// ═══════════════════════════════════════════════════════════════
// Add Stop Screen - Ajout d'un arrêt (recherche adresse)
// ═══════════════════════════════════════════════════════════════

class AddStopScreen extends StatefulWidget {
  final String tourId;

  const AddStopScreen({super.key, required this.tourId});

  @override
  State<AddStopScreen> createState() => _AddStopScreenState();
}

class _AddStopScreenState extends State<AddStopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _packageController = TextEditingController();
  final _serviceDurationController = TextEditingController(text: '5');

  StopPriority _priority = StopPriority.medium;
  String? _timeWindowStart;
  String? _timeWindowEnd;

  // TODO: Remplacer par Google Places Autocomplete pour un vrai geocoding
  double _latitude = 0;
  double _longitude = 0;

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _packageController.dispose();
    _serviceDurationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final billing = context.watch<BillingProvider>();
    final tourProvider = context.watch<TourProvider>();
    final tour = tourProvider.currentTour;

    // Stops restants
    final remaining = SubscriptionCheck.remainingStops(
      billing.currentPlan,
      tour?.stopCount ?? 0,
    );

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSurfaceColor,
        elevation: 0,
        title: const Text('Ajouter un arrêt', style: TextStyle(color: kOnSurfaceColor)),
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
            // Info limite
            if (remaining >= 0)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: remaining <= 2 ? kWarningColor.withOpacity(0.1) : kPrimaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      remaining <= 2 ? Icons.warning_amber : Icons.info_outline,
                      color: remaining <= 2 ? kWarningColor : kPrimaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$remaining arrêt${remaining > 1 ? 's' : ''} restant${remaining > 1 ? 's' : ''}',
                      style: TextStyle(
                        color: remaining <= 2 ? kWarningColor : kPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (remaining <= 2)
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/paywall'),
                        child: const Text('Upgrader'),
                      ),
                  ],
                ),
              ),

            // Adresse (obligatoire)
            _buildSection('Adresse *', [
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration(
                  'Rechercher une adresse...',
                  Icons.search,
                ).copyWith(
                  helperText: 'Saisissez une adresse complète',
                ),
                validator: (v) => v == null || v.isEmpty ? 'Adresse requise' : null,
                // TODO: Intégrer Google Places Autocomplete ici
                onChanged: (value) {
                  // Placeholder - en prod, chercher via Google Places API
                },
              ),
              const SizedBox(height: 8),
              // Latitude / Longitude manuelles (temporaire)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: _inputDecoration('Latitude', Icons.gps_fixed),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                      onChanged: (v) => _latitude = double.tryParse(v) ?? 0,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      decoration: _inputDecoration('Longitude', Icons.gps_fixed),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                      onChanged: (v) => _longitude = double.tryParse(v) ?? 0,
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 16),

            // Client (optionnel)
            _buildSection('Client', [
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('Nom du client', Icons.person),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                decoration: _inputDecoration('Téléphone', Icons.phone),
                keyboardType: TextInputType.phone,
              ),
            ]),
            const SizedBox(height: 16),

            // Détails livraison
            _buildSection('Livraison', [
              TextFormField(
                controller: _notesController,
                decoration: _inputDecoration('Notes', Icons.note),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _packageController,
                decoration: _inputDecoration('Infos colis', Icons.inventory_2),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _serviceDurationController,
                decoration: _inputDecoration('Temps de service (min)', Icons.timer),
                keyboardType: TextInputType.number,
              ),
            ]),
            const SizedBox(height: 16),

            // Priorité
            _buildSection('Priorité', [
              SegmentedButton<StopPriority>(
                segments: const [
                  ButtonSegment(value: StopPriority.low, label: Text('Basse')),
                  ButtonSegment(value: StopPriority.medium, label: Text('Moyenne')),
                  ButtonSegment(value: StopPriority.high, label: Text('Haute')),
                  ButtonSegment(value: StopPriority.urgent, label: Text('Urgent')),
                ],
                selected: {_priority},
                onSelectionChanged: (selected) {
                  if (SubscriptionCheck.canUsePriorities(billing.currentPlan) ||
                      selected.first == StopPriority.medium) {
                    setState(() => _priority = selected.first);
                  } else {
                    showAppSnackbar(
                      context: context,
                      type: SnackbarType.info,
                      description: 'Priorités disponibles à partir du plan Lite',
                    );
                  }
                },
              ),
            ]),
            const SizedBox(height: 16),

            // Créneau horaire
            if (SubscriptionCheck.canUseTimeWindows(billing.currentPlan))
              _buildSection('Créneau horaire', [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectTime(true),
                        child: InputDecorator(
                          decoration: _inputDecoration('Début', Icons.access_time),
                          child: Text(
                            _timeWindowStart ?? 'HH:mm',
                            style: TextStyle(
                              color: _timeWindowStart != null ? kOnSurfaceColor : kSecondaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward, color: kSecondaryText),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectTime(false),
                        child: InputDecorator(
                          decoration: _inputDecoration('Fin', Icons.access_time),
                          child: Text(
                            _timeWindowEnd ?? 'HH:mm',
                            style: TextStyle(
                              color: _timeWindowEnd != null ? kOnSurfaceColor : kSecondaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ]),

            const SizedBox(height: 32),
            CustomButton(
              title: 'Ajouter l\'arrêt',
              icon: Icons.add_location_alt,
              width: double.infinity,
              onPressed: () => _addStop(context),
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
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: kOnSurfaceColor)),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: kPrimaryColor, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Future<void> _selectTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      final formatted = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isStart) {
          _timeWindowStart = formatted;
        } else {
          _timeWindowEnd = formatted;
        }
      });
    }
  }

  Future<void> _addStop(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final billing = context.read<BillingProvider>();
    final tourProvider = context.read<TourProvider>();

    final stop = StopModel(
      id: const Uuid().v4(),
      address: _addressController.text,
      latitude: _latitude,
      longitude: _longitude,
      customerName: _nameController.text.isEmpty ? null : _nameController.text,
      customerPhone: _phoneController.text.isEmpty ? null : _phoneController.text,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      packageInfo: _packageController.text.isEmpty ? null : _packageController.text,
      priority: _priority,
      serviceDurationMinutes: int.tryParse(_serviceDurationController.text) ?? 5,
      timeWindowStart: _timeWindowStart,
      timeWindowEnd: _timeWindowEnd,
    );

    final success = await tourProvider.addStop(stop, currentPlan: billing.currentPlan);

    if (success) {
      showAppSnackbar(
        context: context,
        type: SnackbarType.success,
        description: 'Arrêt ajouté',
      );
      Navigator.pop(context);
    } else if (tourProvider.hasError) {
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: tourProvider.errorMessage,
      );
    }
  }
}
