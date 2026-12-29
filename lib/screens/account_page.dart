import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_config.dart';
import '../data/geography_data.dart';
import '../services/update_service.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/update_dialog.dart';
import 'auth_page.dart';
import 'business_card_page.dart';
import 'favorites_page.dart';
import 'legal_pages.dart';
import 'location_picker_page.dart';
import 'notifications_page.dart';
import 'offers_page.dart';
import 'support_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.store,
    required this.onOpenCart,
  });

  final ZoolStore store;
  final VoidCallback onOpenCart;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _checkingUpdate = false;

  Future<void> _checkForUpdates() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final result = await UpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);

    if (result.hasUpdate) {
      await showUpdateAvailableDialog(context, result.update!);
    } else if (result.hasError) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.errorMessage!)));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('أنت تستخدم أحدث إصدار (v${AppConfig.appVersion})'),
          ),
        );
    }
  }

  Future<void> _editProfile() async {
    final user = widget.store.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final cities = citiesForCountry(widget.store.country.code);
    var cityName = cities.any((c) => c.name == user.cityName)
        ? user.cityName
        : cities.first.name;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'تعديل بيانات الحساب',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: cityName,
                  decoration: const InputDecoration(labelText: 'المدينة'),
                  items: cities
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.name,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => cityName = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: AppColors.yellow,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      final res = widget.store.updateProfile(
        fullName: nameCtrl.text,
        phone: phoneCtrl.text,
        cityName: cityName,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _editAddress() async {
    final controller =
        TextEditingController(text: widget.store.deliveryAddress);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'عنوان التوصيل الافتراضي',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: '${widget.store.cityName} - الحي، الشارع',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.black,
              foregroundColor: AppColors.yellow,
            ),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      widget.store.updateDeliveryAddress(result);
    }
  }

  void _showTransactionsSheet() {
    final txs = widget.store.transactions;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (context) => SafeArea(
        child: txs.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد معاملات دفع مسجلة حتى الآن.',
                  textAlign: TextAlign.center,
                ),
              )
            : ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  const Text(
                    'سجل المعاملات المالية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  ...txs.map(
                    (tx) => ListTile(
                      leading: Icon(Icons.receipt_rounded, color: tx.status.color),
                      title: Text('${tx.methodLabel} · ${tx.id}'),
                      subtitle: Text(
                        'طلب: ${tx.orderId}${tx.referenceNumber.isNotEmpty ? ' · مرجع: ${tx.referenceNumber}' : ''}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${tx.amount} ${tx.currencySymbol}',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            tx.status.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: tx.status.color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الحساب المحلي'),
        content: const Text(
          'سيتم حذف بيانات حسابك والموافقة والمفضلة من هذا الجهاز. هل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.redPin,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      widget.store.deleteCurrentAccount();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الحساب المحلي')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final country = store.country;
    final user = store.currentUser;
    final consent = store.latestConsentForCurrentUser;
    final unread = store.unreadNotificationCount;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(24),
            ),
            child: user == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          BrandLogo(size: 56),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'حساب ZOOLFAST',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'سجّل الدخول لحفظ طلباتك ومفضلتك وموافقتك',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.black,
                                foregroundColor: AppColors.yellow,
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AuthPage(store: store),
                                ),
                              ),
                              child: const Text(
                                'تسجيل الدخول',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.black),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AuthPage(
                                    store: store,
                                    initialRegister: true,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'إنشاء حساب',
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      const BrandLogo(size: 62),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              user.email,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.charcoal,
                              ),
                            ),
                            if (user.phone.isNotEmpty)
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  user.phone,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              '${country.flag} ${store.cityName} · ${country.currency}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'تعديل الحساب',
                        onPressed: _editProfile,
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // Location & Preferences
          Card(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.public_rounded),
                  title: const Text(
                    'الدولة والمدينة والعملة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle:
                      Text('${country.name} · ${store.cityName} (${country.currency})'),
                  trailing: Text(
                    country.flag,
                    style: const TextStyle(fontSize: 22),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LocationPickerPage(store: store),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(
                    'عنوان التوصيل الافتراضي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    store.deliveryAddress.isEmpty
                        ? 'لم يتم تحديد عنوان بعد'
                        : store.deliveryAddress,
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: _editAddress,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: const Text(
                    'سجل المعاملات المالية',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${store.transactions.length} معاملة مسجلة'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showTransactionsSheet,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick shortcuts
          Card(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.redPin,
                  ),
                  title: const Text(
                    'المفضلة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${store.favoriteShopIds.length} متجر · ${store.favoriteProductIds.length} منتج',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FavoritesPage(
                        store: store,
                        onOpenCart: widget.onOpenCart,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_offer_rounded),
                  title: const Text(
                    'العروض والكوبونات',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OffersPage(
                        store: store,
                        onOpenCart: widget.onOpenCart,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_rounded),
                  title: const Text(
                    'مركز الإشعارات',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: unread > 0
                      ? CircleAvatar(
                          radius: 11,
                          backgroundColor: AppColors.redPin,
                          child: Text(
                            '$unread',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationsPage(store: store),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent_rounded),
                  title: const Text(
                    'الدعم الفني وواتساب',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SupportPage(store: store),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Legal, Backup, Updates, Business Card
          Card(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.gavel_rounded),
                  title: const Text(
                    'الشروط والأحكام',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    consent != null
                        ? 'تمت الموافقة (${consent.termsVersion}) · ${consent.acceptedDate} ${consent.acceptedTime}'
                        : 'إصدار ${AppConfig.termsVersion}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text(
                    'سياسة الخصوصية',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyPage(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text(
                    'نسخ احتياطي للبيانات (JSON آمن)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onTap: () {
                    final json = store.exportSafeBackupJson();
                    Clipboard.setData(ClipboardData(text: json));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ النسخة الاحتياطية الآمنة للحافظة'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.system_update_rounded),
                  title: const Text(
                    'التحقق من التحديثات',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle:
                      const Text('الإصدار الحالي v${AppConfig.appVersion}'),
                  trailing: _checkingUpdate
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.black,
                          ),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _checkingUpdate ? null : _checkForUpdates,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.business_center_rounded),
                  title: const Text(
                    'بطاقة المؤسس والشراكات',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BusinessCardPage(),
                    ),
                  ),
                ),
                if (user != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onTap: () {
                      store.logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تسجيل الخروج بنجاح')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.delete_forever_outlined,
                      color: AppColors.redPin,
                    ),
                    title: const Text(
                      'حذف الحساب المحلي',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.redPin,
                      ),
                    ),
                    onTap: _confirmDeleteAccount,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'ZOOLFAST · الإصدار ${AppConfig.appVersion} (${AppConfig.buildNumber})',
              style: TextStyle(color: AppColors.muted, fontSize: 11.5),
            ),
          ),
          const CopyrightFooter(),
        ],
      ),
    );
  }
}
