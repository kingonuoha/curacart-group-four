import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/currency_formatter.dart';
import '../../features/orders/order_history_screen.dart';
import '../../shared/widgets/app_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onTabChange});

  final ValueChanged<int> onTabChange;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (state.cart.isEmpty) return EmptyCartView(onTabChange: onTabChange);
    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'My Cart',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => onTabChange(0),
            ),
            trailing: TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear cart?'),
                    content: const Text(
                      'This removes every item from your local cart.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await state.clearCart();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cart cleared.')),
                    );
                  }
                }
              },
              child: const Text(
                'Clear all',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              children: [
                for (final item in state.cart) _CartItemTile(item: item),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Summary',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 26),
                        _SummaryRow(
                          label: 'Subtotal',
                          value: formatNaira(state.cartSubtotal),
                        ),
                        const SizedBox(height: 18),
                        const _SummaryRow(
                          label: 'Delivery',
                          value: 'Free',
                          valueColor: AppColors.secondary,
                        ),
                        const SizedBox(height: 18),
                        _SummaryRow(
                          label: 'Taxes',
                          value: formatNaira(state.cartTax),
                        ),
                        const Divider(height: 40),
                        _SummaryRow(
                          label: 'Total',
                          value: formatNaira(state.cartTotal),
                          large: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: PrimaryButton(
              label: 'Proceed to Checkout',
              onPressed: () async {
                final order = await state.checkout();
                if (!context.mounted) return;
                if (order == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Your cart is empty.')),
                  );
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Order ${order.id} created locally.')),
                );
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyCartView extends StatelessWidget {
  const EmptyCartView({super.key, required this.onTabChange});

  final ValueChanged<int> onTabChange;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'My Cart',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => onTabChange(0),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 96,
                      backgroundColor: AppColors.surfaceContainerLow,
                      child: Icon(
                        Icons.shopping_cart_outlined,
                        size: 92,
                        color: AppColors.surfaceTint,
                      ),
                    ),
                    const SizedBox(height: 56),
                    const Text(
                      'Your cart is empty',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Browse medicines and add items to your cart',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 46),
                    OutlinedButton(
                      onPressed: () => onTabChange(1),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(220, 56),
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: const Text(
                        'Start Shopping',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final medicine = state.medicineById(item.medicineId);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: MedicineImageTile(medicine: medicine, height: 56),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${medicine.category} - ${medicine.packSize}',
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatNaira(medicine.price),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    state.removeFromCart(medicine.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${medicine.name} removed from cart.'),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
                QuantityStepper(
                  quantity: item.quantity,
                  onChanged: (value) =>
                      state.updateQuantity(medicine.id, value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.large = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool large;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: large ? 26 : 20,
              fontWeight: large ? FontWeight.w900 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: large ? 32 : 20,
            fontWeight: FontWeight.w900,
            color: valueColor ?? (large ? AppColors.primary : null),
          ),
        ),
      ],
    );
  }
}
