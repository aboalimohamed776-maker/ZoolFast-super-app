import 'package:flutter/material.dart';
import '../services/update_service.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/update_dialog.dart';
import 'account_page.dart';
import 'cart_page.dart';
import 'home_page.dart';
import 'orders_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.store,
    this.autoCheckUpdates = true,
  });

  final ZoolStore store;
  final bool autoCheckUpdates;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.autoCheckUpdates) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _silentUpdateCheck());
    }
  }

  Future<void> _silentUpdateCheck() async {
    final result = await UpdateService.checkForUpdate();
    if (!mounted || !result.hasUpdate) return;
    await showUpdateAvailableDialog(context, result.update!);
  }

  void _goToTab(int index) {
    if (_tab == index) return;
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.store.cartItemCount;
    final pages = [
      HomePage(store: widget.store, onOpenCart: () => _goToTab(2)),
      OrdersPage(
        store: widget.store,
        onOpenHome: () => _goToTab(0),
        onOpenCart: () => _goToTab(2),
      ),
      CartPage(
        store: widget.store,
        onOpenHome: () => _goToTab(0),
        onOrderConfirmed: () => _goToTab(1),
      ),
      AccountPage(store: widget.store),
    ];

    return Scaffold(
      body: Watermarked(
        child: IndexedStack(
          index: _tab,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _goToTab,
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.yellow.withAlpha(140),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: widget.store.orders.isNotEmpty,
              label: Text('${widget.store.orders.length}'),
              backgroundColor: AppColors.black,
              textColor: AppColors.yellow,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: 'الطلبات',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              backgroundColor: AppColors.redPin,
              textColor: AppColors.white,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              backgroundColor: AppColors.redPin,
              textColor: AppColors.white,
              child: const Icon(Icons.shopping_cart_rounded),
            ),
            label: 'السلة',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
