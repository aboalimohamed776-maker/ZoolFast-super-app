import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import 'product_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.store,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final country = store.country;
        final favShops =
            kShops.where((s) => store.isShopFavorite(s.id)).toList();
        final favProducts = <Product>[];
        for (final shop in kShops) {
          for (final product in shop.products) {
            if (store.isProductFavorite(product.id)) {
              favProducts.add(product);
            }
          }
        }

        final isEmpty = favShops.isEmpty && favProducts.isEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('المفضلة')),
          body: isEmpty
              ? const Column(
                  children: [
                    Expanded(
                      child: EmptyStateView(
                        icon: Icons.favorite_border_rounded,
                        title: 'قائمة المفضلة فارغة',
                        subtitle:
                            'اضغط على أيقونة القلب بجانب أي متجر أو منتج لحفظه هنا',
                      ),
                    ),
                    CopyrightFooter(),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  children: [
                    if (favShops.isNotEmpty) ...[
                      SectionHeader(title: 'المتاجر المفضلة (${favShops.length})'),
                      const SizedBox(height: 10),
                      ...favShops.map((shop) => Card(
                            color: AppColors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: ListTile(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductPage(
                                    store: store,
                                    shop: shop,
                                    onOpenCart: onOpenCart,
                                  ),
                                ),
                              ),
                              leading: SafeNetworkImage(
                                url: shop.image,
                                width: 54,
                                height: 54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(
                                shop.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                '⭐ ${shop.rating} · ${shop.workingHours}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.redPin,
                                ),
                                onPressed: () =>
                                    store.toggleFavoriteShop(shop.id),
                              ),
                            ),
                          )),
                      const SizedBox(height: 18),
                    ],
                    if (favProducts.isNotEmpty) ...[
                      SectionHeader(
                        title: 'المنتجات المفضلة (${favProducts.length})',
                      ),
                      const SizedBox(height: 10),
                      ...favProducts.map((product) {
                        final shop = shopById(product.shopId);
                        final price = product.priceForCountry(country.code);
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              '${shop?.name ?? ''} · ${price != null ? country.formatAmount(price) : 'غير متاح في ${country.name}'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (shop != null && price != null)
                                  IconButton(
                                    tooltip: 'إضافة للسلة',
                                    icon: const Icon(
                                      Icons.add_shopping_cart_rounded,
                                      color: AppColors.black,
                                    ),
                                    onPressed: () {
                                      store.addProduct(shop, product);
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'تمت إضافة "${product.name}" إلى السلة',
                                            ),
                                          ),
                                        );
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.favorite_rounded,
                                    color: AppColors.redPin,
                                  ),
                                  onPressed: () =>
                                      store.toggleFavoriteProduct(product.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                    const CopyrightFooter(),
                  ],
                ),
        );
      },
    );
  }
}
