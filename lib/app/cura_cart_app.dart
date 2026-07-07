import 'package:flutter/material.dart';

import '../core/models/app_state.dart';
import '../core/storage/local_database_repository.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/registration_screen.dart';
import '../features/catalog/medicine_details_screen.dart';
import '../features/catalog/nearby_pharmacies_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/orders/order_history_screen.dart';
import '../features/shell/app_shell.dart';
import 'app_theme.dart';

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope is missing above this widget.');
    return scope!.notifier!;
  }
}

class CuraCartApp extends StatefulWidget {
  const CuraCartApp({super.key});

  @override
  State<CuraCartApp> createState() => _CuraCartAppState();
}

class _CuraCartAppState extends State<CuraCartApp> {
  final AppState state = AppState(
    database: SharedPreferencesDatabase(),
  );

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'Cura Cart',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
            routes: {
              SplashScreen.route: (_) => const SplashScreen(),
              OnboardingScreen.route: (_) => const OnboardingScreen(),
              LoginScreen.route: (_) => const LoginScreen(),
              RegistrationScreen.route: (_) => const RegistrationScreen(),
              AppShell.route: (_) => const AppShell(),
              OrderHistoryScreen.route: (_) => const OrderHistoryScreen(),
              NearbyPharmaciesScreen.route: (_) => const NearbyPharmaciesScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == MedicineDetailsScreen.route) {
                return MaterialPageRoute(
                  builder: (_) => MedicineDetailsScreen(
                    medicineId: settings.arguments! as String,
                  ),
                );
              }
              return null;
            },
            initialRoute: SplashScreen.route,
          );
        },
      ),
    );
  }
}
