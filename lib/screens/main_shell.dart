import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../data/legal_texts.dart';
import '../services/update_service.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/update_dialog.dart';
import 'account_page.dart';
import 'cart_page.dart';
import 'home_page.dart';
import 'legal_pages.dart';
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
  bool _reconsentShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybePromptTermsReconsent();
      if (widget.autoCheckUpdates) {
        _silentUpdateCheck();
      }
    });
  }

  Future<void> _silentUpdateCheck() async {
    final result = await UpdateService.checkForUpdate();
    if (!mounted || !result.hasUpdate) return;
    await showUpdateAvailableDialog(context, result.update!);
  }

  Future<void> _maybePromptTermsReconsent() async {
    if (_reconsentShown || !mounted || !widget.store.needsTermsReconsent) return;
    _reconsentShown = true;
    var checked = false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'تحديث الشروط والأحكام',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تم تحديث الشروط والأحكام إلى الإصدار ${AppConfig.termsVersion}. يرجى الاطلاع والموافقة للاستمرار.',
                style: TextStyle(fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TermsPage()),
                    ),
                    child: const Text('الشروط والأحكام'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyPage(),
                      ),
                    ),
                    child: const Text('سياسة الخصوصية'),
                  ),
                ],
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: checked,
                onChanged: (v) => setDialogState(() => checked = v ?? false),
                title: const Text(
                  kConsentCheckboxText,
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: AppColors.yellow,
              ),
              onPressed: checked
                  ? () {
                      widget.store.acceptUpdatedTerms();
                      Navigator.pop(dialogContext);
                    }
                  : null,
              child: const Text('موافق'),
            ),
          ],
        ),
      ),
    );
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
      AccountPage(store: widget.store, onOpenCart: () => _goToTab(2)),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: pages,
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
