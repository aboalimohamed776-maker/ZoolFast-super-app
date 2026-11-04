import 'package:flutter/material.dart';

const yellow = Color(0xFFFFD700);
const black = Color(0xFF000000);
const redPin = Color(0xFFD62828);

class Country {
  const Country(this.name, this.currency, this.symbol, this.flag);
  final String name;
  final String currency;
  final String symbol;
  final String flag;
}

const countries = <Country>[
  Country('السودان', 'SDG', 'جنيه', '🇸🇩'),
  Country('السعودية', 'SAR', 'ر.س', '🇸🇦'),
  Country('مصر', 'EGP', 'ج.م', '🇪🇬'),
  Country('الإمارات', 'AED', 'د.إ', '🇦🇪'),
  Country('قطر', 'QAR', 'ر.ق', '🇶🇦'),
];

class Shop {
  const Shop(this.name, this.rating, this.image, this.category);
  final String name;
  final double rating;
  final String image;
  final String category;
}

const shops = <Shop>[
  Shop('مطعم النيل الأزرق', 4.9, 'https://picsum.photos/seed/zool-restaurant/800/520', 'مطاعم'),
  Shop('سوبرماركت الميناء', 4.7, 'https://picsum.photos/seed/zool-market/800/520', 'سوبرماركت'),
  Shop('صيدلية الشفاء', 4.8, 'https://picsum.photos/seed/zool-pharmacy/800/520', 'صيدلية'),
  Shop('خيرات بورتسودان', 4.6, 'https://picsum.photos/seed/zool-vegetables/800/520', 'خضار'),
  Shop('ZoolFast Bankak', 4.9, 'https://picsum.photos/seed/zool-bankak/800/520', 'بنكك تحويل'),
  Shop('كاش إكسبرس', 4.5, 'https://picsum.photos/seed/zool-cash/800/520', 'كاش'),
];

final categories = <Map<String, dynamic>>[
  {'name': 'مطاعم', 'icon': Icons.restaurant, 'color': const Color(0xFFFF8A00)},
  {'name': 'سوبرماركت', 'icon': Icons.shopping_basket, 'color': const Color(0xFF2E7D32)},
  {'name': 'صيدلية', 'icon': Icons.local_pharmacy, 'color': const Color(0xFF1976D2)},
  {'name': 'خضار', 'icon': Icons.grass, 'color': const Color(0xFF43A047)},
  {'name': 'بنكك تحويل', 'icon': Icons.account_balance_wallet, 'color': const Color(0xFF6A1B9A)},
  {'name': 'كاش', 'icon': Icons.payments, 'color': const Color(0xFFD62828)},
];

class CartLine {
  CartLine(this.shop, this.product, this.price);
  final Shop shop;
  final String product;
  final double price;
}

class ZoolStore extends ChangeNotifier {
  Country country = countries.first;
  final cart = <CartLine>[];
  final orders = <String>[];

  void selectCountry(Country value) {
    country = value;
    notifyListeners();
  }

  void add(Shop shop, String product, double price) {
    cart.add(CartLine(shop, product, price));
    notifyListeners();
  }

  void remove(CartLine line) {
    cart.remove(line);
    notifyListeners();
  }

  double get total => cart.fold(0, (sum, item) => sum + item.price);

  void checkout() {
    if (cart.isEmpty) return;
    orders.insert(0, 'طلب ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} · ${total.toStringAsFixed(0)} ${country.symbol}');
    cart.clear();
    notifyListeners();
  }
}

void main() => runApp(const ZoolFastApp());

class ZoolFastApp extends StatefulWidget {
  const ZoolFastApp({super.key});

  @override
  State<ZoolFastApp> createState() => _ZoolFastAppState();
}

class _ZoolFastAppState extends State<ZoolFastApp> with SingleTickerProviderStateMixin {
  final store = ZoolStore();
  bool started = false;
  late final AnimationController intro;

  @override
  void initState() {
    super.initState();
    intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  }

  @override
  void dispose() {
    intro.dispose();
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: yellow, fontFamily: 'Arial'),
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: started
            ? MainShell(store: store)
            : SplashPage(animation: intro, onStart: () => setState(() => started = true)),
      ),
    );
  }
}

class Watermarked extends StatelessWidget {
  const Watermarked({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        PositionedDirectional(
          end: 14,
          bottom: 16,
          child: Opacity(opacity: .1, child: Image.asset('assets/logo.png', width: 74, height: 74)),
        ),
      ],
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 48, this.dark = false});
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) => Image.asset(dark ? 'assets/logo_dark.png' : 'assets/logo.png', width: size, height: size);
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key, required this.animation, required this.onStart});
  final AnimationController animation;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: yellow,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut), child: const Logo(size: 190)),
                const SizedBox(height: 26),
                const Text('ZoolFast', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: black)),
                const SizedBox(height: 8),
                const Text('من السوق لحد باب بيتك ⚡', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: black)),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: black, foregroundColor: yellow),
                    onPressed: onStart,
                    child: const Text('ابدأ الآن', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store});
  final ZoolStore store;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(store: widget.store),
      OrdersPage(store: widget.store),
      CartPage(store: widget.store),
      AccountPage(store: widget.store),
    ];
    return Scaffold(
      body: Watermarked(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        indicatorColor: yellow.withOpacity(.6),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'الطلبات'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'السلة'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});
  final ZoolStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: yellow,
            pinned: true,
            title: const Row(children: [Logo(size: 42), SizedBox(width: 10), Text('ZoolFast', style: TextStyle(color: black, fontWeight: FontWeight.w900))]),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: DropdownButton<Country>(
                  value: store.country,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.expand_more, color: black),
                  items: countries.map((c) => DropdownMenuItem(value: c, child: Text('${c.flag} ${c.currency}'))).toList(),
                  onChanged: (value) { if (value != null) store.selectCountry(value); },
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مرحباً بك في ZoolFast', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('اطلب كل احتياجاتك من ${store.country.name} · ${store.country.currency}', style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 22),
                  const Text('التصنيفات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: categories.map((category) {
                      final color = category['color'] as Color;
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopListPage(store: store, category: category['name'] as String))),
                        child: Card(
                          color: color.withOpacity(.12),
                          elevation: 0,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(category['icon'] as IconData, color: color, size: 32),
                            const SizedBox(height: 7),
                            Text(category['name'] as String, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ]),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessCardPage())),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(20)),
                      child: const Row(children: [Logo(size: 56, dark: true), SizedBox(width: 14), Expanded(child: Text('بطاقة ZoolFast\nتواصل معنا وابدأ شراكتك', style: TextStyle(color: yellow, fontWeight: FontWeight.bold, fontSize: 16))), Icon(Icons.arrow_back_ios, color: yellow, size: 18)]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ShopListPage extends StatelessWidget {
  const ShopListPage({super.key, required this.store, required this.category});
  final ZoolStore store;
  final String category;

  @override
  Widget build(BuildContext context) {
    final filtered = shops.where((s) => s.category == category).toList();
    return Scaffold(
      appBar: AppBar(backgroundColor: yellow, title: Text(category, style: const TextStyle(color: black, fontWeight: FontWeight.bold)), leading: const BackButton(color: black)),
      body: Watermarked(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final shop = filtered[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 16),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductPage(store: store, shop: shop))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Image.network(shop.image, height: 150, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 150, color: yellow, child: const Logo(size: 90))),
                  Padding(padding: const EdgeInsets.all(14), child: Row(children: [Expanded(child: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))), Text('⭐ ${shop.rating}', style: const TextStyle(fontWeight: FontWeight.bold))])),
                  const Padding(padding: EdgeInsetsDirectional.only(start: 14, bottom: 14), child: Text('توصيل خلال 30 دقيقة · Port Sudan', style: TextStyle(color: Colors.grey))),
                ]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  const ProductPage({super.key, required this.store, required this.shop});
  final ZoolStore store;
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final items = ['وجبة ZoolFast المميزة', 'سلة اليوم', 'اختيار العائلة'];
    return Scaffold(
      appBar: AppBar(backgroundColor: yellow, title: Text(shop.name, style: const TextStyle(color: black, fontWeight: FontWeight.bold)), leading: const BackButton(color: black)),
      body: Watermarked(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(shop.image, height: 210, fit: BoxFit.cover)),
            const SizedBox(height: 18),
            ...items.asMap().entries.map((entry) {
              final price = (35 + entry.key * 15).toDouble();
              return Card(child: ListTile(title: Text(entry.value, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('$price ${store.country.symbol}'), trailing: FilledButton(onPressed: () { store.add(shop, entry.value, price); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت الإضافة إلى السلة'))); }, child: const Text('أضف'))));
            }),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.store});
  final ZoolStore store;

  @override
  Widget build(BuildContext context) {
    final hasItems = store.cart.isNotEmpty;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('السلة', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
            if (!hasItems)
              const Expanded(
                child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey), SizedBox(height: 10), Text('السلة فارغة')]),),
              )
            else ...[
              Expanded(
                child: ListView(
                  children: store.cart.map((line) {
                    return Card(
                      child: ListTile(
                        title: Text(line.product),
                        subtitle: Text(line.shop.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${line.price} ${store.country.symbol}'),
                            IconButton(onPressed: () => store.remove(line), icon: const Icon(Icons.delete_outline)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Text('الإجمالي: ${store.total.toStringAsFixed(0)} ${store.country.symbol}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
              const SizedBox(height: 10),
              Text(store.country == countries.first ? 'السودان: التفعيل الأسبوعي عبر بنكك / فوري / أوكاش' : 'الدفع داخل التطبيق · عمولة تشغيل 15%', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: black, foregroundColor: yellow),
                  onPressed: () { store.checkout(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الطلب بنجاح'))); },
                  child: const Text('إتمام الطلب'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key, required this.store});
  final ZoolStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الطلبات', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            if (store.orders.isEmpty)
              const Expanded(child: Center(child: Text('لا توجد طلبات بعد')))
            else
              Expanded(
                child: ListView(
                  children: store.orders.map((order) => Card(child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: Text(order), subtitle: const Text('تم استلام الطلب · جاري التجهيز')))).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.store});
  final ZoolStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Logo(size: 90),
          const SizedBox(height: 10),
          const Text('حسابي', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          ListTile(leading: const Icon(Icons.language), title: const Text('الدولة والعملة'), trailing: Text('${store.country.flag} ${store.country.currency}')),
          ListTile(leading: const Icon(Icons.business), title: const Text('بطاقة المؤسس'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessCardPage()))),
        ],
      ),
    );
  }
}

class BusinessCardPage extends StatelessWidget {
  const BusinessCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(backgroundColor: black, foregroundColor: yellow, title: const Text('بطاقة ZoolFast')),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: yellow, borderRadius: BorderRadius.circular(28)),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Logo(size: 130),
              SizedBox(height: 18),
              Text('ZoolFast', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
              SizedBox(height: 10),
              Text('من السوق لحد باب بيتك ⚡', style: TextStyle(fontWeight: FontWeight.bold)),
              Divider(color: black, height: 32),
              Text('للتواصل والشراكات', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('+249 124 058 142', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}
