import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.store,
    required this.onOpenHome,
    required this.onOrderConfirmed,
  });

  final ZoolStore store;
  final VoidCallback onOpenHome;
  final VoidCallback onOrderConfirmed;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  bool _seededAddress = false;

  @override
  void dispose() {
    _addressController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _confirmCheckout() async {
    final store = widget.store;
    final country = store.country;
    final method = store.selectedPaymentMethod;
    final totalText = country.formatAmount(store.totalLocal);
    final address = _addressController.text.trim().isNotEmpty
        ? _addressController.text.trim()
        : (store.deliveryAddress.isNotEmpty
            ? store.deliveryAddress
            : '${country.city} - توصيل سريع');

    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تأكيد إرسال الطلب',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('عدد القطع: ${store.cartItemCount}'),
            const SizedBox(height: 6),
            Text('طريقة الدفع: ${method.label}'),
            const SizedBox(height: 6),
            Text('العنوان: $address'),
            const Divider(height: 20),
            Text(
              'الإجمالي: $totalText',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.black,
              foregroundColor: AppColors.yellow,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد الطلب'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;

    final order = store.checkout(
      addressOverride: _addressController.text,
      referenceNote: _referenceController.text,
    );
    if (order == null) return;
    _referenceController.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تم تأكيد الطلب ${order.id} بنجاح')),
      );
    widget.onOrderConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    if (!_seededAddress && store.isHydrated && _addressController.text.isEmpty) {
      _addressController.text = store.deliveryAddress;
      _seededAddress = true;
    }

    final country = store.country;
    final availablePayments = paymentMethodsForCountry(country);
    final selectedMethod = store.selectedPaymentMethod;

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
                  'السلة والدفع',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.black,
                  ),
                ),
                const Spacer(),
                if (store.cart.isNotEmpty)
                  TextButton.icon(
                    onPressed: store.clearCart,
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: AppColors.black,
                      size: 18,
                    ),
                    label: const Text(
                      'إفراغ',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: store.cart.isEmpty
                ? EmptyStateView(
                    icon: Icons.shopping_cart_outlined,
                    title: 'السلة فارغة حالياً',
                    subtitle: 'تصفّح التصنيفات وأضف منتجاتك المفضلة للبدء',
                    actionLabel: 'تصفّح المتاجر',
                    onAction: widget.onOpenHome,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: [
                      const SectionHeader(title: 'المنتجات المختارة'),
                      const SizedBox(height: 10),
                      ...store.cart.map((line) {
                        return Card(
                          color: AppColors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        line.productName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        line.shopName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        country.formatAmount(
                                          line.lineTotalLocal(country),
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.yellowSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () =>
                                            store.decrementQuantity(line),
                                        icon: const Icon(Icons.remove_rounded),
                                      ),
                                      Text(
                                        '${line.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () =>
                                            store.incrementQuantity(line),
                                        icon: const Icon(Icons.add_rounded),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => store.removeLine(line),
                                  tooltip: 'حذف',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.redPin,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 18),
                      const SectionHeader(title: 'عنوان التوصيل'),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _addressController,
                        onChanged: store.updateDeliveryAddress,
                        decoration: InputDecoration(
                          hintText:
                              'مثال: ${country.city} - الحي، الشارع، رقم المنزل',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: country.hasLocalActivation
                            ? 'طريقة الدفع والتفعيل (السودان)'
                            : 'طريقة الدفع (${country.name})',
                      ),
                      const SizedBox(height: 10),
                      ...availablePayments.map((method) {
                        final selected = method.id == selectedMethod.id;
                        return Card(
                          color: selected
                              ? AppColors.yellowSoft
                              : AppColors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color:
                                  selected ? AppColors.black : AppColors.border,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => store.selectPaymentMethod(method.id),
                            leading: Icon(
                              method.icon,
                              color: AppColors.black,
                            ),
                            title: Text(
                              method.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              method.subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            trailing: Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              color: selected
                                  ? AppColors.black
                                  : AppColors.muted,
                            ),
                          ),
                        );
                      }),
                      if (selectedMethod.accountHint != null) ...[
                        const SizedBox(height: 4),
                        TextField(
                          controller: _referenceController,
                          decoration: InputDecoration(
                            hintText: selectedMethod.accountHint,
                            prefixIcon: const Icon(Icons.tag_rounded),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _SummaryRow(
                              label: 'المجموع الفرعي',
                              value: country.formatAmount(store.subtotalLocal),
                            ),
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: country.hasLocalActivation
                                  ? 'رسوم التفعيل الأسبوعي (محلي)'
                                  : 'عمولة تشغيل (15%)',
                              value: country.hasLocalActivation
                                  ? 'حسب الباقة'
                                  : country.formatAmount(store.serviceFeeLocal),
                            ),
                            const Divider(height: 22),
                            _SummaryRow(
                              label: 'الإجمالي النهائي',
                              value: country.formatAmount(store.totalLocal),
                              isTotal: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.black,
                            foregroundColor: AppColors.yellow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _confirmCheckout,
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            'إتمام الطلب · ${country.formatAmount(store.totalLocal)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isTotal ? 17 : 13,
      fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600,
      color: isTotal ? AppColors.black : AppColors.muted,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: isTotal
              ? style
              : const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.charcoal,
                ),
        ),
      ],
    );
  }
}
