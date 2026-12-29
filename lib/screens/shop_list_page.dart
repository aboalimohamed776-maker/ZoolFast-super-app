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
  bool _freeDeliveryOnly = false;
  bool _openOnly = false;

  @override
  Widget build(BuildContext context) {
    final shops = widget.store.searchShops(
      _query,
      categoryId: widget.category.id,
      freeDeliveryOnly: _freeDeliveryOnly,
      openOnly: _openOnly,
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'ابحث داخل ${widget.category.name}...',
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      selected: _freeDeliveryOnly,
                      selectedColor: AppColors.yellow,
                      label: const Text('توصيل مجاني'),
                      onSelected: (v) => setState(() => _freeDeliveryOnly = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _openOnly,
                      selectedColor: AppColors.yellow,
                      label: const Text('مفتوح الآن'),
                      onSelected: (v) => setState(() => _openOnly = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: shops.isEmpty
                ? const Column(
                    children: [
                      Expanded(
                        child: EmptyStateView(
                          icon: Icons.storefront_outlined,
                          title: 'لا توجد متاجر مطابقة',
                          subtitle: 'جرّب تغيير عبارة البحث أو إزالة الفلاتر',
                        ),
                      ),
                      CopyrightFooter(),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    itemCount: shops.length + 1,
                    itemBuilder: (context, index) {
                      if (index == shops.length) {
                        return const CopyrightFooter();
                      }
                      final shop = shops[index];
                      final isFav = widget.store.isShopFavorite(shop.id);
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
                              Stack(
                                children: [
                                  SafeNetworkImage(
                                    url: shop.image,
                                    height: 152,
                                  ),
                                  PositionedDirectional(
                                    top: 10,
                                    end: 10,
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => widget.store
                                            .toggleFavoriteShop(shop.id),
                                      ),
                                      child: CircleAvatar(
                                        backgroundColor:
                                            Colors.white.withAlpha(225),
                                        child: Icon(
                                          isFav
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          color: isFav
                                              ? AppColors.redPin
                                              : AppColors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                          child: Text(
                                            '⭐ ${shop.rating}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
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
                                    const SizedBox(height: 8),
                                    Text(
                                      '${shop.isOpen ? 'مفتوح الآن' : 'مغلق'} · ${shop.workingHours} · ${shop.deliveryMinutes} دقيقة (${widget.store.cityName})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: shop.isOpen
                                            ? AppColors.success
                                            : AppColors.redPin,
                                      ),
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
    );
  }
}
