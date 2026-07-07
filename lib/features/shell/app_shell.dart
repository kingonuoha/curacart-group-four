import 'package:flutter/material.dart';

import '../../app/cura_cart_app.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/catalog/catalog_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../shared/widgets/app_widgets.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  static const route = '/home';

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final screens = [
      HomeScreen(onTabChange: (value) => setState(() => index = value)),
      CatalogScreen(onTabChange: (value) => setState(() => index = value)),
      CartScreen(onTabChange: (value) => setState(() => index = value)),
      ProfileScreen(onTabChange: (value) => setState(() => index = value)),
    ];
    // HomeScreen and CatalogScreen handle the 'cart' pop result from
    // MedicineDetailsScreen by calling onTabChange(2) to switch to cart tab.
    return Scaffold(
      body: IndexedStack(index: index, children: screens),
      bottomNavigationBar: BottomNav(
        index: index,
        cartCount: state.cartCount,
        onTap: (value) => setState(() => index = value),
      ),
    );
  }
}
