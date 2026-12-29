import 'package:flutter/material.dart';
import '../data/geography_data.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, required this.store});
  final ZoolStore store;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final TextEditingController _countrySearch = TextEditingController();
  final TextEditingController _citySearch = TextEditingController();
  late Country _selectedCountry;
  late String _selectedCity;

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.store.country;
    _selectedCity = widget.store.cityName;
  }

  @override
  void dispose() {
    _countrySearch.dispose();
    _citySearch.dispose();
    super.dispose();
  }

  Future<void> _requestMissingCity() async {
    final cityCtrl = TextEditingController();
    final regionCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'طلب إضافة مدينة غير مدرجة',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'الدولة المختارة: ${_selectedCountry.flag} ${_selectedCountry.name}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم المدينة أو المنطقة',
                hintText: 'مثال: أم بدة / حي جديد',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: regionCtrl,
              decoration: const InputDecoration(
                labelText: 'الولاية / المحافظة / الإمارة',
              ),
            ),
          ],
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
            child: const Text('إرسال الطلب'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      if (_selectedCountry.code != widget.store.country.code) {
        widget.store.selectCountry(_selectedCountry);
      }
      final res = widget.store.submitCityRequest(
        cityName: cityCtrl.text,
        regionName: regionCtrl.text,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(res.message)));
    }
    cityCtrl.dispose();
    regionCtrl.dispose();
  }

  void _saveAndClose() {
    widget.store.selectCountry(_selectedCountry);
    widget.store.selectCity(_selectedCity);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cQuery = _countrySearch.text.trim().toLowerCase();
    final filteredCountries = kCountries.where((c) {
      if (cQuery.isEmpty) return true;
      return c.name.toLowerCase().contains(cQuery) ||
          c.currency.toLowerCase().contains(cQuery) ||
          c.code.toLowerCase().contains(cQuery);
    }).toList();

    final cities = searchCities(_selectedCountry.code, _citySearch.text);

    return Scaffold(
      appBar: AppBar(title: const Text('اختيار الدولة والمدينة')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.yellowSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.my_location_rounded, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'التحديد التلقائي بالموقع يتطلب تفعيل صلاحية GPS في إصدار الإنتاج — يمكنك الاختيار يدوياً من الدول الست ومدنها الكاملة أدناه.',
                          style: TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: '1. اختر الدولة (العملة المستقلة)'),
                const SizedBox(height: 8),
                TextField(
                  controller: _countrySearch,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن الدولة أو العملة...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filteredCountries.map((country) {
                    final active = country.code == _selectedCountry.code;
                    return ChoiceChip(
                      selected: active,
                      selectedColor: AppColors.yellow,
                      backgroundColor: AppColors.white,
                      label: Text(
                        '${country.flag} ${country.name} (${country.currency})',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: active ? AppColors.black : AppColors.charcoal,
                        ),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedCountry = country;
                          _selectedCity = country.defaultCity;
                          _citySearch.clear();
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: '2. اختر المدينة في ${_selectedCountry.name} (${cities.length})',
                  trailing: TextButton.icon(
                    onPressed: _requestMissingCity,
                    icon: const Icon(Icons.add_location_alt_outlined, size: 16),
                    label: const Text('مدينة غير مدرجة؟'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _citySearch,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'ابحث في مدن وولايات ${_selectedCountry.name}...',
                    prefixIcon: const Icon(Icons.location_city_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                if (cities.isEmpty)
                  EmptyStateView(
                    icon: Icons.location_off_outlined,
                    title: 'لا توجد مدينة مطابقة للبحث',
                    subtitle: 'يمكنك إرسال طلب لإضافة مدينتك مباشرةً',
                    actionLabel: 'طلب إضافة المدينة',
                    onAction: _requestMissingCity,
                  )
                else
                  ...cities.map((city) {
                    final selected = city.name == _selectedCity;
                    return Card(
                      color: selected ? AppColors.yellowSoft : AppColors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: selected ? AppColors.black : AppColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          city.isMajor
                              ? Icons.location_on_rounded
                              : Icons.place_outlined,
                          color: city.isMajor
                              ? AppColors.redPin
                              : AppColors.muted,
                        ),
                        title: Text(
                          city.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          city.region,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.black,
                              )
                            : null,
                        onTap: () => setState(() => _selectedCity = city.name),
                      ),
                    );
                  }),
                const CopyrightFooter(),
              ],
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.yellow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _saveAndClose,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    'حفظ: ${_selectedCountry.flag} $_selectedCity · ${_selectedCountry.currency}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
