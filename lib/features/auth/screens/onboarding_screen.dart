import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/widgets/custom_button.dart';

// ═══════════════════════════════════════════════════════════════
// Écran d'onboarding - Permissions + Introduction
// ═══════════════════════════════════════════════════════════════

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _locationGranted = false;

  final _pages = const [
    _OnboardingPage(
      icon: Icons.route,
      title: 'Planifiez vos tournées',
      description:
          'Ajoutez vos arrêts de livraison et laissez l\'app optimiser votre itinéraire pour gagner du temps.',
      color: kPrimaryColor,
    ),
    _OnboardingPage(
      icon: Icons.map,
      title: 'Suivez votre route',
      description:
          'Visualisez votre itinéraire sur la carte, naviguez avec Google Maps ou Waze vers chaque arrêt.',
      color: kAccentColor,
    ),
    _OnboardingPage(
      icon: Icons.speed,
      title: 'Optimisez automatiquement',
      description:
          'Notre algorithme optimise l\'ordre de vos arrêts pour minimiser les kilomètres parcourus.',
      color: kSuccessColor,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Passer', style: TextStyle(color: kSecondaryText)),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length + 1, // +1 pour la page permission
                onPageChanged: (page) => setState(() => _currentPage = page),
                itemBuilder: (context, index) {
                  if (index < _pages.length) return _pages[index];
                  return _buildPermissionPage();
                },
              ),
            ),

            // Indicateurs + bouton
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length + 1,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i ? kPrimaryColor : kDividerColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: _currentPage == _pages.length ? 'Commencer' : 'Suivant',
                      onPressed: () {
                        if (_currentPage == _pages.length) {
                          _finish();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionPage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _locationGranted ? Icons.check_circle : Icons.location_on,
            size: 80,
            color: _locationGranted ? kSuccessColor : kPrimaryColor,
          ),
          const SizedBox(height: 24),
          const Text(
            'Accès à la localisation',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kOnSurfaceColor),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pour optimiser vos itinéraires et vous guider, nous avons besoin d\'accéder à votre position.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: kSecondaryText, height: 1.5),
          ),
          const SizedBox(height: 32),
          if (!_locationGranted)
            CustomButton(
              title: 'Autoriser la localisation',
              icon: Icons.my_location,
              onPressed: _requestLocationPermission,
            ),
          if (_locationGranted)
            const Text(
              '✓ Localisation autorisée',
              style: TextStyle(color: kSuccessColor, fontWeight: FontWeight.w600, fontSize: 16),
            ),
        ],
      ),
    );
  }

  Future<void> _requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    setState(() {
      _locationGranted = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    });
  }

  Future<void> _finish() async {
    await LocalStorageService.completeOnboarding();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, size: 60, color: color),
          ),
          const SizedBox(height: 32),
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kOnSurfaceColor),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: kSecondaryText, height: 1.5),
          ),
        ],
      ),
    );
  }
}
