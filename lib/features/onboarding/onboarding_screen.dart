import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../features/auth/login_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/app_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const route = '/onboarding';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;

  final slides = const [
    (
      'Order pharmacy essentials',
      'Browse trusted medicines and wellness items from a clean local catalog.',
    ),
    (
      'Find medicines instantly',
      'Browse hundreds of medicines by category, search by name, and get what you need fast.',
    ),
    (
      'Checkout locally',
      'Add items to your cart, review totals, and keep order history available offline.',
    ),
  ];

  /// Completes onboarding and sends the user to login or home if already signed in.
  Future<void> _finish() async {
    final state = AppStateScope.of(context);
    await state.completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      state.currentUserId == null ? LoginScreen.route : AppShell.route,
    );
  }

  @override
  Widget build(BuildContext context) {
    final slide = slides[step];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Hero illustration for each onboarding slide
              Container(
                height: 280,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Icon(
                  [Icons.medical_services_rounded, Icons.search_rounded, Icons.shopping_cart_rounded][step],
                  size: 160,
                  color: AppColors.primaryContainer,
                ),
              ),
              const SizedBox(height: 56),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: i == step ? 34 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: i == step
                            ? AppColors.primaryContainer
                            : AppColors.outlineVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 48),
              Text(
                slide.$1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                slide.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  color: AppColors.outline,
                  height: 1.45,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: step == slides.length - 1 ? 'Get Started' : 'Next',
                backgroundColor: AppColors.primaryContainer,
                onPressed: step == slides.length - 1
                    ? _finish
                    : () => setState(() {
                        step++;
                      }),
              ),
              TextButton(
                onPressed: _finish,
                child: const Text(
                  'Skip',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
