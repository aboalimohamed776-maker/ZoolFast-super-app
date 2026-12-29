import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({
    super.key,
    required this.store,
    required this.shop,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final Shop shop;
  final VoidCallback onOpenCart;

  Future<void> _showProductDetails(
    BuildContext context,
    Product product,
  ) async {
    final country = store.country;
    ProductOption? selectedOption =
        product.options.isNotEmpty ? product.options.first : null;
    var qty = 1;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final basePrice = product.priceForCountry(country.code) ?? 0;
          final extra = selectedOption?.extraForCountry(country.code) ?? 0;
          final unitPrice = basePrice + extra;
          final isFav = store.isProductFavorite(product.id);

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          store.toggleFavoriteProduct(product.id);
                          setSheetState(() {});
                        },
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav ? AppColors.redPin : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    shop.name,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: AppColors.charcoal,
                    ),
                  ),
                  if (product.options.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'خيارات المنتج',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: product.options.map((opt) {
                        final optExtra = opt.extraForCountry(country.code);
                        final selected = selectedOption?.label == opt.label;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: AppColors.yellow,
                          label: Text(
                            optExtra > 0
                                ? '${opt.label} (+${country.formatAmount(optExtra)})'
                                : opt.label,
                            style: const TextStyle(fontSize: 12),
                          ),
                          onSelected: (_) =>
                              setSheetState(() => selectedOption = opt),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.yellowSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: qty > 1
                                  ? () => setSheetState(() => qty -= 1)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Text(
                              '$qty',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: () => setSheetState(() => qty += 1),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.black,
                              foregroundColor: AppColors.yellow,
                            ),
                            onPressed: product.isAvailable
                                ? () {
                                    for (var i = 0; i < qty; i++) {
                                      store.addProduct(
                                        shop,
                                        product,
                                        option: selectedOption,
                                      );
                                    }
                                    Navigator.pop(sheetContext);
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'تمت إضافة "${product.name}" (×$qty) إلى السلة',
                                          ),
                                        ),
                                      );
                                  }
                                : null,
                            child: Text(
                              product.isAvailable
                                  ? 'إضافة · ${country.formatAmount(unitPrice * qty)}'
                                  : 'غير متوفر حالياً',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final country = store.country;
        final cartCount = store.cartItemCount;
        final category = categoryById(shop.categoryId);
        final isShopFav = store.isShopFavorite(shop.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(shop.name),
            actions: [
              IconButton(
                tooltip: 'المفضلة',
                onPressed: () => store.toggleFavoriteShop(shop.id),
                icon: Icon(
                  isShopFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isShopFav ? AppColors.redPin : AppColors.black,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              cartCount > 0 ? 96 : 16,
            ),
            children: [
              SafeNetworkImage(
                url: shop.image,
                height: 200,
                borderRadius: BorderRadius.circular(22),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${category.name} · ${store.cityName}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          shop.description,
                          style: const TextStyle(
                            color: AppColors.charcoal,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.yellowSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '⭐ ${shop.rating}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _InfoBadge(
                    icon: shop.isOpen
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    text: shop.isOpen ? 'مفتوح الآن' : 'مغلق حالياً',
                    color: shop.isOpen ? AppColors.success : AppColors.redPin,
                  ),
                  _InfoBadge(
                    icon: Icons.access_time_rounded,
                    text: shop.workingHours,
                    color: AppColors.charcoal,
                  ),
                  _InfoBadge(
                    icon: Icons.delivery_dining_rounded,
                    text: '${shop.deliveryMinutes} دقيقة',
                    color: AppColors.charcoal,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'المنتجات المتوفرة'),
              const SizedBox(height: 10),
              ...shop.products.map((product) {
                final localPrice = product.priceForCountry(country.code);
                final compareAt = product.compareAtForCountry(country.code);
                final isProdFav = store.isProductFavorite(product.id);
                final defaultOpt =
                    product.options.isNotEmpty ? product.options.first : null;
                final qty = store.quantityOf(
                  product.id,
                  option: defaultOpt?.label ?? '',
                );

                return Card(
                  color: AppColors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: qty > 0 ? AppColors.black : AppColors.border,
                      width: qty > 0 ? 1.4 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _showProductDetails(context, product),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (product.tag != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.yellow,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          product.tag!,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    if (product.discountPercent > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.redPin,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '-${product.discountPercent}%',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                    height: 1.35,
                                  ),
                                ),
                                if (product.options.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'خيارات متعددة (${product.options.length}) — اضغط للتفاصيل',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.charcoal,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                if (localPrice != null)
                                  Row(
                                    children: [
                                      Text(
                                        country.formatAmount(localPrice),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          color: AppColors.black,
                                        ),
                                      ),
                                      if (compareAt != null) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          country.formatAmount(compareAt),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.muted,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ],
                                  )
                                else
                                  Text(
                                    'غير متوفر في ${country.name}',
                                    style: const TextStyle(
                                      color: AppColors.redPin,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    store.toggleFavoriteProduct(product.id),
                                icon: Icon(
                                  isProdFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 20,
                                  color: isProdFav
                                      ? AppColors.redPin
                                      : AppColors.muted,
                                ),
                              ),
                              if (localPrice != null && product.isAvailable)
                                qty == 0
                                    ? FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.black,
                                          foregroundColor: AppColors.yellow,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () =>
                                            product.options.isNotEmpty
                                                ? _showProductDetails(
                                                    context,
                                                    product,
                                                  )
                                                : store.addProduct(
                                                    shop,
                                                    product,
                                                  ),
                                        child: const Text(
                                          'أضف',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.yellowSoft,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () =>
                                                  store.decrementProductById(
                                                product.id,
                                                option: defaultOpt?.label ?? '',
                                              ),
                                              icon: const Icon(
                                                Icons.remove_rounded,
                                                size: 18,
                                              ),
                                            ),
                                            Text(
                                              '$qty',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () => store.addProduct(
                                                shop,
                                                product,
                                                option: defaultOpt,
                                              ),
                                              icon: const Icon(
                                                Icons.add_rounded,
                                                size: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const CopyrightFooter(),
            ],
          ),
          bottomSheet: cartCount == 0
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: const Border(
                        top: BorderSide(color: AppColors.border),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withAlpha(15),
                          blurRadius: 12,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.black,
                          foregroundColor: AppColors.yellow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                          onOpenCart();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'عرض السلة ($cartCount)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              country.formatAmount(store.totalLocal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
