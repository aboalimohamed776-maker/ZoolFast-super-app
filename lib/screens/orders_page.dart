import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({
    super.key,
    required this.store,
    required this.onOpenHome,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenCart;

  String _formatTimestamp(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$dd/$mo · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final orders = store.orders;

    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.yellow,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                const Text(
                  'الطلبات',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.black,
                  ),
                ),
                const Spacer(),
                if (orders.isNotEmpty)
                  Text(
                    '${orders.length} طلب',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'لا توجد طلبات حتى الآن',
                    subtitle: 'بعد إتمام طلبك من السلة سيظهر هنا مع حالة التنفيذ',
                    actionLabel: 'ابدأ التسوق',
                    onAction: onOpenHome,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final orderCountry = countryByCode(order.countryCode);
                      final isDelivered =
                          order.status == OrderStatus.delivered;
                      return Card(
                        color: AppColors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    order.id,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: order.status.color.withAlpha(31),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      order.status.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: order.status.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${orderCountry.flag} ${_formatTimestamp(order.createdAt)} · ${order.totalUnits} قطع',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const Divider(height: 20),
                              Text(
                                order.summaryText,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'الدفع: ${order.paymentMethodLabel}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              if (order.deliveryAddress.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'العنوان: ${order.deliveryAddress}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    orderCountry.formatAmount(order.totalLocal),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!isDelivered)
                                    TextButton(
                                      onPressed: () =>
                                          store.advanceOrderStatus(order.id),
                                      child: const Text('تحديث الحالة'),
                                    ),
                                  const SizedBox(width: 4),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      store.reorder(order);
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'تمت إعادة إضافة عناصر الطلب إلى السلة',
                                            ),
                                          ),
                                        );
                                      onOpenCart();
                                    },
                                    icon: const Icon(
                                      Icons.replay_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('إعادة الطلب'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
