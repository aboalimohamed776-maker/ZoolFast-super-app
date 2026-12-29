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
  final TextEditingController _couponController = TextEditingController();
  bool _seededAddress = false;

  @override
  void dispose() {
    _addressController.dispose();
    _referenceController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final res = widget.store.applyCoupon(_couponController.text);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: res.success ? AppColors.charcoal : AppColors.redPin,
        ),
      );
  }

  Future<void> _confirmCheckout() async {
    final store = widget.store;
    if (store.isSubmittingOrder || store.cart.isEmpty) return;
    final country = store.country;
    final method = store.selectedPaymentMethod;
    final address = _addressController.text.trim().isNotEmpty
        ? _addressController.text.trim()
        : (store.deliveryAddress.isNotEmpty
            ? store.deliveryAddress
            : '${store.cityName} — توصيل سريع');

    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'مراجعة وتأكيد الطلب',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('المدينة: ${country.flag} ${store.cityName}'),
            const SizedBox(height: 4),
            Text('عدد القطع: ${store.cartItemCount}'),
            const SizedBox(height: 4),
            Text('طريقة الدفع: ${method.label} (${method.statusLabel})'),
            const SizedBox(height: 4),
            Text('العنوان: $address'),
            if (store.discountLocal > 0) ...[
              const SizedBox(height: 4),
              Text(
                'الخصم (${store.appliedCouponCode}): -${country.formatAmount(store.discountLocal)}',
                style: const TextStyle(color: AppColors.success),
              ),
            ],
            const Divider(height: 18),
            Text(
              'الإجمالي النهائي: ${country.formatAmount(store.totalLocal)}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            if (method.requiresVerification) ...[
              const SizedBox(height: 8),
              const Text(
                'سيُسجّل الدفع بحالة "بانتظار التحقق" حتى تتم مطابقة المعاملة.',
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('تعديل'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.black,
              foregroundColor: AppColors.yellow,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('إرسال الطلب'),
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
    _couponController.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تم تسجيل الطلب ${order.id} بنجاح')),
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
                ? Column(
                    children: [
                      Expanded(
                        child: EmptyStateView(
                          icon: Icons.shopping_cart_outlined,
                          title: 'السلة فارغة حالياً',
                          subtitle:
                              'تصفّح التصنيفات وأضف منتجاتك المفضلة للبدء',
                          actionLabel: 'تصفّح المتاجر',
                          onAction: widget.onOpenHome,
                        ),
                      ),
                      const CopyrightFooter(),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
                                      if (line.selectedOption.isNotEmpty)
                                        Text(
                                          'الخيار: ${line.selectedOption}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.charcoal,
                                          ),
                                        ),
                                      Text(
                                        line.shopName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        country
                                            .formatAmount(line.lineTotalLocal),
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
                      const SizedBox(height: 16),
                      const SectionHeader(title: 'كوبون الخصم'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(
                                hintText: 'ZOOL10 / FREEDEL / WINTER15',
                                prefixIcon: Icon(Icons.discount_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 50,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.black,
                                foregroundColor: AppColors.yellow,
                              ),
                              onPressed: _applyCoupon,
                              child: const Text('تطبيق'),
                            ),
                          ),
                        ],
                      ),
                      if (store.appliedCouponCode.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              'الكوبون المطبّق: ${store.appliedCouponCode}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.success,
                                fontSize: 12.5,
                              ),
                            ),
                            TextButton(
                              onPressed: store.removeCoupon,
                              child: const Text('إزالة'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      const SectionHeader(title: 'عنوان التوصيل'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _addressController,
                        onChanged: store.updateDeliveryAddress,
                        decoration: InputDecoration(
                          hintText:
                              'مثال: ${store.cityName} - الحي، الشارع، رقم المنزل',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SectionHeader(
                        title: 'طريقة الدفع (${country.name})',
                      ),
                      const SizedBox(height: 8),
                      ...availablePayments.map((method) {
                        final selected = method.id == selectedMethod.id;
                        final disabled = !method.isAvailable;
                        return Card(
                          color: disabled
                              ? const Color(0xFFF3F4F6)
                              : (selected
                                  ? AppColors.yellowSoft
                                  : AppColors.white),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color:
                                  selected ? AppColors.black : AppColors.border,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: ListTile(
                            enabled: method.isAvailable,
                            onTap: method.isAvailable
                                ? () => store.selectPaymentMethod(method.id)
                                : null,
                            leading: Icon(
                              method.icon,
                              color: disabled
                                  ? AppColors.muted
                                  : AppColors.black,
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    method.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: disabled
                                        ? AppColors.border
                                        : (method.requiresVerification
                                            ? AppColors.yellow
                                            : AppColors.success.withAlpha(35)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    method.statusLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: disabled
                                          ? AppColors.muted
                                          : (method.requiresVerification
                                              ? AppColors.black
                                              : AppColors.success),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              method.subtitle,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.muted,
                              ),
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
                      const SizedBox(height: 18),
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
                              label: 'رسوم التوصيل (${store.cityName})',
                              value: store.deliveryFeeLocal == 0
                                  ? 'مجاني'
                                  : country
                                      .formatAmount(store.deliveryFeeLocal),
                            ),
                            if (store.discountLocal > 0) ...[
                              const SizedBox(height: 8),
                              _SummaryRow(
                                label: 'خصم الكوبون (${store.appliedCouponCode})',
                                value:
                                    '-${country.formatAmount(store.discountLocal)}',
                                valueColor: AppColors.success,
                              ),
                            ],
                            const Divider(height: 22),
                            _SummaryRow(
                              label: 'الإجمالي النهائي',
                              value: country.formatAmount(store.totalLocal),
                              isTotal: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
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
                          onPressed:
                              store.isSubmittingOrder ? null : _confirmCheckout,
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            'مراجعة وإتمام الطلب · ${country.formatAmount(store.totalLocal)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const CopyrightFooter(),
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
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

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
              : TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: valueColor ?? AppColors.charcoal,
                ),
        ),
      ],
    );
  }
}
