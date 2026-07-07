import 'package:cura_cart/app/cura_cart_app.dart';
import 'package:cura_cart/core/models/app_models.dart';
import 'package:cura_cart/core/models/app_state.dart';
import 'package:cura_cart/core/storage/local_database.dart';
import 'package:cura_cart/features/auth/login_screen.dart';
import 'package:cura_cart/features/auth/registration_screen.dart';
import 'package:cura_cart/features/onboarding/onboarding_screen.dart';
import 'package:cura_cart/features/onboarding/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test LocalDatabase that returns minimal data so screens don't crash.
class TestLocalDatabase implements LocalDatabase {
  @override
  Future<void> load() async {}

  @override
  Future<void> persist(Map<String, dynamic> data) async {}

  @override
  Future<Map<String, dynamic>?> fetchData() async => {
        'schemaVersion': 1,
        'session': {
          'isOnboardingComplete': true,
          'currentUserId': 'user_test',
        },
        'settings': {'darkMode': false},
        'medicines': <dynamic>[],
        'categories': <dynamic>[],
        'cart': {'items': <dynamic>[]},
        'orders': <dynamic>[],
        'users': [
          {
            'id': 'user_test',
            'fullName': 'Test User',
            'email': 'test@example.com',
            'password': 'pass',
            'avatarInitials': 'TU',
            'rememberMe': false,
          },
        ],
      };

  @override
  List<Medicine> getMedicines() => [];

  @override
  List<Category> getCategories() => [];

  @override
  List<CartItem> getCart() => [];

  @override
  List<LocalOrder> getOrders() => [];

  @override
  List<LocalUser> getUsers() => [
        LocalUser(
          id: 'user_test',
          fullName: 'Test User',
          email: 'test@example.com',
          password: 'pass',
          avatarInitials: 'TU',
          rememberMe: false,
        ),
      ];

  @override
  Map<String, dynamic> getSession() => {
        'isOnboardingComplete': true,
        'currentUserId': 'user_test',
      };

  @override
  Map<String, dynamic> getSettings() => {'darkMode': false};
}

/// Helper: wraps the given widget in a MaterialApp with AppStateScope.
Widget wrapWithAppState(Widget child) {
  final state = AppState(database: TestLocalDatabase());
  return MaterialApp(
    home: AppStateScope(state: state, child: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ---------------------------------------------------------------------------
  // Widget smoke tests -- verify each screen renders without crashing.
  // ---------------------------------------------------------------------------
  group('SplashScreen smoke test', () {
    testWidgets('renders without crashing', (tester) async {
      // Use a large surface to avoid layout issues.
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(wrapWithAppState(const SplashScreen()));
      // Let the delayed navigation timer fire.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      // Verify brand elements are present.
      expect(find.text('Cura Cart'), findsOneWidget);
      expect(find.text('Your pharmacy, simplified'), findsOneWidget);
    });
  });

  group('OnboardingScreen smoke test', () {
    testWidgets('renders without crashing', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(wrapWithAppState(const OnboardingScreen()));
      await tester.pump();

      // Verify first slide content.
      expect(find.text('Order pharmacy essentials'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('advances to next slide on tap', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(wrapWithAppState(const OnboardingScreen()));
      await tester.pump();

      // Tap "Next" to advance.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Second slide title appears.
      expect(find.text('Find medicines instantly'), findsOneWidget);
    });
  });

  group('LoginScreen smoke test', () {
    testWidgets('renders without crashing', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(wrapWithAppState(const LoginScreen()));
      await tester.pump();

      // Core elements should be present.
      expect(find.text('Cura Cart'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      // The button label is "Sign In" inside ElevatedButton.
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text("Don't have an account? "), findsOneWidget);
    });
  });

  group('RegistrationScreen smoke test', () {
    testWidgets('renders without crashing', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        wrapWithAppState(const RegistrationScreen()),
      );
      await tester.pump();

      // Core elements should be present.
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Join Cura Cart to start ordering'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Already have an account? '), findsOneWidget);
    });
  });
}
