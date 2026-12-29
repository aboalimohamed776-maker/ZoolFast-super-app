import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import 'business_card_page.dart';
import 'favorites_page.dart';
import 'location_picker_page.dart';
import 'notifications_page.dart';
import 'offers_page.dart';
import 'product_page.dart';
import 'shop_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.store,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  bool _freeDeliveryOnly = false;
  bool _dailyOffersOnly = false;
  bool _openOnly = false;
  String _sortBy = 'popular';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final country = store.country;
    final city = store.cityName;
    final query = store.searchQuery.trim();
    final hasActiveFilters =
        query.isNotEmpty || _freeDeliveryOnly || _dailyOffersOnly || _openOnly;

    final filteredShops = store.searchShops(
      query,
      freeDeliveryOnly: _freeDeliveryOnly,
      dailyOffersOnly: _dailyOffersOnly,
      openOnly: _openOnly,
      sortBy: _sortBy,
    );

    final nearbyShops =
        kShops.where((s) => s.servesCountry(country.code)).toList();
    final popularShops = List<Shop>.from(nearbyShops)
      ..sort((a, b) => b.orderCount.compareTo(a.orderCount));
    final freeDeliveryShops =
        nearbyShops.where((s) => s.hasFreeDelivery).toList();
    final allProducts = allProductsForCountry(country.code);
    final bestSellers = allProducts.where((p) => p.isBestSeller).toList();
    final recommended = allProducts.where((p) => p.isRecommended).toList();
    final discounted = allProducts.where((p) => p.discountPercent > 0).toList();
    final unread = store.unreadNotificationCount;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.yellow,
            pinned: true,
            titleSpacing: 12,
            title: const Row(
              children: [
                BrandLogo(size: 36),
                SizedBox(width: 8),
                Text(
                  'ZOOLFAST',
                  style: TextStyle(
                    color: AppColors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'المفضلة',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FavoritesPage(
                      store: store,
                      onOpenCart: widget.onOpenCart,
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.black,
                ),
              ),
              IconButton(
                tooltip: 'الإشعارات',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NotificationsPage(store: store),
                  ),
                ),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  backgroundColor: AppColors.redPin,
                  textColor: AppColors.white,
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Country & City selector banner
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LocationPickerPage(store: store),
                      ),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.redPin,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${country.flag} $city · ${country.name} (${country.currency})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                    color: AppColors.black,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'توصيل مجاني للطلبات فوق ${country.formatAmount(country.freeDeliveryThreshold)}',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.expand_more_rounded,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Advanced search bar
                  TextField(
                    controller: _searchController,
                    onChanged: store.setSearchQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن متجر، مطعم، دواء، إلكترونيات، أو منتج...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                store.setSearchQuery('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter & Sort chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          selected: _freeDeliveryOnly,
                          selectedColor: AppColors.yellow,
                          label: const Text('توصيل مجاني'),
                          onSelected: (v) =>
                              setState(() => _freeDeliveryOnly = v),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          selected: _dailyOffersOnly,
                          selectedColor: AppColors.yellow,
                          label: const Text('عروض يومية'),
                          onSelected: (v) =>
                              setState(() => _dailyOffersOnly = v),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          selected: _openOnly,
                          selectedColor: AppColors.yellow,
                          label: const Text('مفتوح الآن'),
                          onSelected: (v) => setState(() => _openOnly = v),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _sortBy,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(
                              value: 'popular',
                              child: Text('الأكثر طلباً',
                                  style: TextStyle(fontSize: 12)),
                            ),
                            DropdownMenuItem(
                              value: 'rating',
                              child: Text('الأعلى تقييماً',
                                  style: TextStyle(fontSize: 12)),
                            ),
                            DropdownMenuItem(
                              value: 'fastest',
                              child: Text('الأسرع توصيلاً',
                                  style: TextStyle(fontSize: 12)),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _sortBy = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (hasActiveFilters) ...[
                    SectionHeader(
                      title: 'نتائج البحث (${filteredShops.length})',
                      trailing: TextButton(
                        onPressed: () {
                          _searchController.clear();
                          store.setSearchQuery('');
                          setState(() {
                            _freeDeliveryOnly = false;
                            _dailyOffersOnly = false;
                            _openOnly = false;
                          });
                        },
                        child: const Text('مسح الكل'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (filteredShops.isEmpty)
                      const EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'لا توجد متاجر مطابقة',
                        subtitle: 'جرّب تقليل الفلاتر أو البحث بكلمة أخرى',
                      )
                    else
                      ...filteredShops.map(
                        (shop) => _ShopRowCard(
                          shop: shop,
                          store: store,
                          onOpenCart: widget.onOpenCart,
                        ),
                      ),
                  ] else ...[
                    // Daily Offers Banner
                    SectionHeader(
                      title: 'العروض اليومية والخصومات',
                      trailing: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OffersPage(
                              store: store,
                              onOpenCart: widget.onOpenCart,
                            ),
                          ),
                        ),
                        child: const Text('كل العروض'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 126,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: kOffers.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final offer = kOffers[index];
                          final dark = offer.isSeasonal;
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OffersPage(
                                  store: store,
                                  onOpenCart: widget.onOpenCart,
                                ),
                              ),
                            ),
                            child: Container(
                              width: 248,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: dark ? AppColors.black : AppColors.yellow,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: dark
                                          ? AppColors.yellow
                                          : AppColors.black,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      offer.badge,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: dark
                                            ? AppColors.black
                                            : AppColors.yellow,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    offer.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: dark
                                          ? AppColors.yellow
                                          : AppColors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    offer.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: dark
                                          ? Colors.white70
                                          : AppColors.charcoal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 8 Categories Grid
                    const SectionHeader(title: 'تصنيفات المتاجر'),
                    const SizedBox(height: 10),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.78,
                      children: kCategories.map((category) {
                        return _CategoryCard(
                          category: category,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ShopListPage(
                                store: store,
                                category: category,
                                onOpenCart: widget.onOpenCart,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Nearby shops
                    SectionHeader(title: 'متاجر قريبة منك في $city'),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 244,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: nearbyShops.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) => _ShopCarouselCard(
                          shop: nearbyShops[index],
                          store: store,
                          onOpenCart: widget.onOpenCart,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Free delivery offers
                    if (freeDeliveryShops.isNotEmpty) ...[
                      const SectionHeader(title: 'عروض التوصيل المجاني'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 244,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: freeDeliveryShops.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) => _ShopCarouselCard(
                            shop: freeDeliveryShops[index],
                            store: store,
                            onOpenCart: widget.onOpenCart,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Best selling products
                    if (bestSellers.isNotEmpty) ...[
                      const SectionHeader(title: 'المنتجات الأكثر مبيعاً'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 162,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: bestSellers.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) => _ProductMiniCard(
                            product: bestSellers[index],
                            store: store,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Discounted products
                    if (discounted.isNotEmpty) ...[
                      const SectionHeader(title: 'الخصومات'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 162,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: discounted.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) => _ProductMiniCard(
                            product: discounted[index],
                            store: store,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Most popular shops
                    const SectionHeader(title: 'المتاجر الأكثر طلباً'),
                    const SizedBox(height: 10),
                    ...popularShops.take(3).map(
                          (shop) => _ShopRowCard(
                            shop: shop,
                            store: store,
                            onOpenCart: widget.onOpenCart,
                          ),
                        ),
                    const SizedBox(height: 16),

                    // Recommended products
                    if (recommended.isNotEmpty) ...[
                      const SectionHeader(title: 'المنتجات المقترحة لك'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 162,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recommended.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) => _ProductMiniCard(
                            product: recommended[index],
                            store: store,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Transparency note about catalog source
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'الكتالوج الحالي يعمل ببيانات محلية تمهيدية بأسعار مستقلة لكل دولة حتى ربط خادم المتاجر الفعلي.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.muted,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Business card banner
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BusinessCardPage(),
                        ),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.black,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            BrandLogo(size: 52, dark: true),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'بطاقة ZOOLFAST للشراكات',
                                    style: TextStyle(
                                      color: AppColors.yellow,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'انضم كمتجر أو مندوب وتواصل معنا مباشرة',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColors.yellow,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const CopyrightFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});
  final CategoryItem category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: category.color.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(category.icon, color: category.color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 10.5,
                  height: 1.2,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopCarouselCard extends StatelessWidget {
  const _ShopCarouselCard({
    required this.shop,
    required this.store,
    required this.onOpenCart,
  });

  final Shop shop;
  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final isFav = store.isShopFavorite(shop.id);
    return SizedBox(
      width: 244,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SafeNetworkImage(url: shop.image, height: 112),
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: InkWell(
                      onTap: () => store.toggleFavoriteShop(shop.id),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white.withAlpha(225),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: isFav ? AppColors.redPin : AppColors.black,
                        ),
                      ),
                    ),
                  ),
                  if (shop.discountLabel != null)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.yellow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          shop.discountLabel!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              shop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            '⭐ ${shop.rating}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shop.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '⏱ ${shop.deliveryMinutes} دقيقة · ${store.cityName}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopRowCard extends StatelessWidget {
  const _ShopRowCard({
    required this.shop,
    required this.store,
    required this.onOpenCart,
  });

  final Shop shop;
  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final category = categoryById(shop.categoryId);
    final isFav = store.isShopFavorite(shop.id);
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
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
          width: 60,
          height: 60,
          borderRadius: BorderRadius.circular(14),
        ),
        title: Text(
          shop.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${category.name} · ⭐ ${shop.rating} · ${shop.deliveryMinutes} د\n${shop.workingHours}',
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        trailing: IconButton(
          onPressed: () => store.toggleFavoriteShop(shop.id),
          icon: Icon(
            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFav ? AppColors.redPin : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _ProductMiniCard extends StatelessWidget {
  const _ProductMiniCard({required this.product, required this.store});
  final Product product;
  final ZoolStore store;

  @override
  Widget build(BuildContext context) {
    final country = store.country;
    final shop = shopById(product.shopId);
    final price = product.priceForCountry(country.code) ?? 0;
    final compareAt = product.compareAtForCountry(country.code);
    final isFav = store.isProductFavorite(product.id);

    return Container(
      width: 186,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (product.discountPercent > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.redPin,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '-${product.discountPercent}%',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else if (product.tag != null)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.tag!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              InkWell(
                onTap: () => store.toggleFavoriteProduct(product.id),
                child: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 18,
                  color: isFav ? AppColors.redPin : AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            shop?.name ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (compareAt != null)
                      Text(
                        country.formatAmount(compareAt),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      country.formatAmount(price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (shop != null && product.isAvailable)
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.yellow,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    store.addProduct(
                      shop,
                      product,
                      option: product.options.isNotEmpty
                          ? product.options.first
                          : null,
                    );
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('تمت إضافة "${product.name}" إلى السلة'),
                        ),
                      );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
