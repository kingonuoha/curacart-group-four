import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/currency_formatter.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/app_widgets.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  static const route = '/order-history';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final sortedOrders = [...state.orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: ScreenHeader(
        title: 'Cura Cart',
        brand: true,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: BrandLogo(size: 32),
        ),
        trailing: const IconButton(
          icon: Icon(Icons.notifications_outlined),
          onPressed: null,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          const Text(
            'My Orders',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 24),
          if (sortedOrders.isEmpty)
            const _OrdersEmptyState()
          else
            for (final order in sortedOrders) _OrderCard(order: order),
          const SizedBox(height: 36),
          const _NoMoreOrdersCard(),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final LocalOrder order;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final itemCount = order.items.fold(0, (sum, item) => sum + item.quantity);
    final delivered = order.status == 'delivered';
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatDate(order.createdAt)} - $itemCount items',
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(delivered ? 'Delivered' : 'Processing'),
                  backgroundColor: delivered
                      ? AppColors.secondaryContainer
                      : AppColors.primaryContainer,
                  labelStyle: TextStyle(
                    color: delivered
                        ? AppColors.onSecondaryContainer
                        : AppColors.onPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text('Total', style: TextStyle(fontSize: 18)),
                const Spacer(),
                Text(
                  formatNaira(order.total),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            TextButton.icon(
              onPressed: () {
                final names = order.items
                    .map((item) => state.medicineById(item.medicineId).name)
                    .join(', ');
                showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.id}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(names),
                        const SizedBox(height: 12),
                        Text(
                          'Total: ${formatNaira(order.total)}',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text(
                'View Details',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoMoreOrdersCard extends StatelessWidget {
  const _NoMoreOrdersCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 72,
            backgroundColor: AppColors.surfaceContainer,
            child: Icon(
              Icons.receipt_long_rounded,
              size: 70,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'No more orders',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your completed orders will appear here once they are processed.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 22),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pushNamed(AppShell.route),
            child: const Text('Shop Now'),
          ),
        ],
      ),
    );
  }
}

class _OrdersEmptyState extends StatelessWidget {
  const _OrdersEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 80, bottom: 40),
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 92, color: AppColors.outline),
          SizedBox(height: 18),
          Text(
            'No orders yet',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
