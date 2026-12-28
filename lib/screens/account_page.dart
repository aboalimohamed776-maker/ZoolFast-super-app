import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/update_service.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/update_dialog.dart';
import 'business_card_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.store});
  final ZoolStore store;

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

  Future<void> _pickCountry(BuildContext context) async {
    final selected = await showModalBottomSheet<Country>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'اختر الدولة والعملة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            ...kCountries.map((c) {
              final active = c.code == widget.store.country.code;
              return ListTile(
                leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                title: Text(
                  '${c.name} · ${c.city}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(c.currency),
                trailing: active
                    ? const Icon(Icons.check_circle_rounded,
                        color: AppColors.black)
                    : null,
                onTap: () => Navigator.pop(context, c),
              );
            }),
          ],
        ),
      ),
    );
    if (selected != null) widget.store.selectCountry(selected);
  }

  Future<void> _editAddress(BuildContext context) async {
    final controller = TextEditingController(text: widget.store.deliveryAddress);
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
            hintText: '${widget.store.country.city} - الحي، الشارع',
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

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final country = store.country;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const BrandLogo(size: 68),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'حسابي في ZoolFast',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${country.flag} ${country.name} · ${country.city}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
                    'الدولة والعملة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${country.city} · ${country.currency}'),
                  trailing: Text(
                    '${country.flag} ${country.symbol}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () => _pickCountry(context),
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
                  onTap: () => _editAddress(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payment_rounded),
                  title: const Text(
                    'طريقة الدفع المفضلة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(store.selectedPaymentMethod.label),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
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
                  leading: const Icon(Icons.system_update_rounded),
                  title: const Text(
                    'التحقق من التحديثات',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('الإصدار الحالي v${AppConfig.appVersion}'),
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
                if (store.orders.isNotEmpty) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.redPin,
                    ),
                    title: const Text(
                      'مسح سجل الطلبات',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.redPin,
                      ),
                    ),
                    onTap: () {
                      store.clearOrders();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم مسح سجل الطلبات')),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'ZoolFast · الإصدار ${AppConfig.appVersion} (${AppConfig.buildNumber})',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
