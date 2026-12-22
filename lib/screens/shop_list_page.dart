import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import 'product_page.dart';

class ShopListPage extends StatefulWidget {
  const ShopListPage({
    super.key,
    required this.store,
    required this.category,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final CategoryItem category;
  final VoidCallback onOpenCart;

  @override
  State<ShopListPage> createState() => _ShopListPageState();
}

class _ShopListPageState extends State<ShopListPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final shops = widget.store.searchShops(
      _query,
      categoryId: widget.category.id,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
      ),
      body: Watermarked(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'ابحث داخل ${widget.category.name}...',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: shops.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.storefront_outlined,
                      title: 'لا توجد متاجر مطابقة',
                      subtitle: 'جرّب تغيير عبارة البحث لعرض جميع المتاجر',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: shops.length,
                      itemBuilder: (context, index) {
                        final shop = shops[index];
                        return Card(
                          color: AppColors.white,
                          elevation: 0,
                          clipBehavior: Clip.antiAlias,
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductPage(
                                  store: widget.store,
                                  shop: shop,
                                  onOpenCart: widget.onOpenCart,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SafeNetworkImage(url: shop.image, height: 156),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              shop.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 17,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.yellowSoft,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  size: 16,
                                                  color: Color(0xFFD97706),
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  '${shop.rating}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        shop.description,
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.schedule_rounded,
                                            size: 15,
                                            color: AppColors.charcoal,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${shop.deliveryMinutes} دقيقة · ${widget.store.country.city}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.charcoal,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${shop.products.length} منتجات',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.muted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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
      ),
    );
  }
}
