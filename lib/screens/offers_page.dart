import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_data.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import 'product_page.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({
    super.key,
    required this.store,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final country = store.country;
    final city = store.cityName;
    final bestSellers = allProductsForCountry(country.code)
        .where((p) => p.isBestSeller)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('العروض والكوبونات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        children: [
          const SectionHeader(title: 'العروض اليومية والموسمية'),
          const SizedBox(height: 10),
          ...kOffers.where((o) => o.cityOnly == null || o.cityOnly == city).map(
                (offer) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: offer.isSeasonal ? AppColors.black : AppColors.yellow,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: offer.isSeasonal
                                    ? AppColors.yellow
                                    : AppColors.black,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                offer.badge,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: offer.isSeasonal
                                      ? AppColors.black
                                      : AppColors.yellow,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              offer.title,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: offer.isSeasonal
                                    ? AppColors.yellow
                                    : AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              offer.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: offer.isSeasonal
                                    ? Colors.white70
                                    : AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: offer.isSeasonal
                              ? AppColors.yellow
                              : AppColors.black,
                          foregroundColor: offer.isSeasonal
                              ? AppColors.black
                              : AppColors.yellow,
                        ),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: offer.couponCode),
                          );
                          final res = store.applyCoupon(offer.couponCode);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  res.success
                                      ? res.message
                                      : 'تم نسخ الكود ${offer.couponCode} — ${res.message}',
                                ),
                              ),
                            );
                        },
                        child: Text(
                          offer.couponCode,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'كوبونات الخصم المتاحة'),
          const SizedBox(height: 10),
          ...kCoupons.map((coupon) {
            final cityRestricted =
                coupon.cityOnly != null && coupon.cityOnly != city;
            final minOrder = coupon.minOrderFor(country.code);
            return Card(
              color: AppColors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.yellowSoft,
                  child: Icon(
                    coupon.freeDelivery
                        ? Icons.local_shipping_outlined
                        : Icons.discount_outlined,
                    color: AppColors.black,
                  ),
                ),
                title: Text(
                  '${coupon.title} (${coupon.code})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${coupon.description}${minOrder > 0 ? '\nالحد الأدنى: ${country.formatAmount(minOrder)}' : ''}${cityRestricted ? '\nمخصص لمدينة ${coupon.cityOnly}' : ''}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                trailing: TextButton(
                  onPressed: () {
                    final res = store.applyCoupon(coupon.code);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(res.message)));
                  },
                  child: const Text('تطبيق'),
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          const SectionHeader(title: 'المنتجات الأكثر مبيعاً'),
          const SizedBox(height: 10),
          ...bestSellers.map((product) {
            final shop = shopById(product.shopId);
            final price = product.priceForCountry(country.code) ?? 0;
            return Card(
              color: AppColors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${shop?.name ?? ''} · ${country.formatAmount(price)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                trailing: shop == null
                    ? null
                    : FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.black,
                          foregroundColor: AppColors.yellow,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductPage(
                              store: store,
                              shop: shop,
                              onOpenCart: onOpenCart,
                            ),
                          ),
                        ),
                        child: const Text('عرض'),
                      ),
              ),
            );
          }),
          const CopyrightFooter(),
        ],
      ),
    );
  }
}
