import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../core/services/geolocation_service.dart';
import '../../features/auth/login_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/app_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const route = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _routed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeWhenReady();
  }

  /// Waits for local data to load before deciding where the user should begin.
  Future<void> _routeWhenReady() async {
    final state = AppStateScope.of(context);
    if (_routed || !state.isReady) return;
    _routed = true;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final geo = await GeolocationService().fetchLocation();
    if (geo != null) {
      debugPrint('GeoLocation: ${geo.country} (${geo.countryCode})');
    }
    if (!mounted) return;
    final next = !state.isOnboardingComplete
        ? OnboardingScreen.route
        : state.currentUserId == null
        ? LoginScreen.route
        : AppShell.route;
    Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  Widget build(BuildContext context) {
    _routeWhenReady();
    return Scaffold(
      backgroundColor: AppColors.primaryContainer,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BrandLogo(size: 96, inverted: true),
            SizedBox(height: 20),
            Text(
              'Cura Cart',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your pharmacy, simplified',
              style: TextStyle(
                color: AppColors.onPrimaryContainer,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 180),
            // Circular arc loader: track ring + spinning arc
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                children: [
                  CircularProgressIndicator(
                    value: 1.0,
                    color: AppColors.secondaryContainer,
                    strokeWidth: 4,
                  ),
                  CircularProgressIndicator(
                    color: Color(0xFF34C6A0),
                    strokeWidth: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
