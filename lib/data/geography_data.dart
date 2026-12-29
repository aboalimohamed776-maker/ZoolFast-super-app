/// Comprehensive administrative geography database for the 6 ZOOLFAST markets:
/// Sudan (SD), Saudi Arabia (SA), Egypt (EG), Qatar (QA), Jordan (JO), Oman (OM).
///
/// Prices and delivery fees are defined independently per country in [Country]
/// rather than assumed via automatic currency conversion.
class CityEntry {
  const CityEntry({
    required this.name,
    required this.region,
    required this.countryCode,
    this.isMajor = false,
  });

  final String name;
  final String region;
  final String countryCode;
  final bool isMajor;

  String get displayLabel => '$name — $region';
}

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.defaultCity,
    required this.currency,
    required this.symbol,
    required this.flag,
    required this.dialCode,
    required this.decimalDigits,
    required this.baseDeliveryFee,
    required this.freeDeliveryThreshold,
    required this.hasLocalActivation,
  });

  final String code;
  final String name;
  final String defaultCity;
  final String currency;
  final String symbol;
  final String flag;
  final String dialCode;
  final int decimalDigits;

  /// Independent local market delivery fee in [currency].
  final double baseDeliveryFee;

  /// Independent local minimum order subtotal for free delivery offer.
  final double freeDeliveryThreshold;

  /// Sudan supports local activation via Bankak / Fawry / Ocash.
  final bool hasLocalActivation;

  String formatAmount(double amount) {
    final negative = amount < 0;
    final absVal = amount.abs();
    final fixed = absVal.toStringAsFixed(decimalDigits);
    final parts = fixed.split('.');
    final digits = parts.first;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    final formatted =
        decimalDigits > 0 ? '${buffer.toString()}.${parts[1]}' : buffer.toString();
    return '${negative ? '-' : ''}$formatted $symbol';
  }
}

const List<Country> kCountries = [
  Country(
    code: 'SD',
    name: 'السودان',
    defaultCity: 'بورتسودان',
    currency: 'SDG',
    symbol: 'ج.س',
    flag: '🇸🇩',
    dialCode: '+249',
    decimalDigits: 0,
    baseDeliveryFee: 2500,
    freeDeliveryThreshold: 25000,
    hasLocalActivation: true,
  ),
  Country(
    code: 'SA',
    name: 'السعودية',
    defaultCity: 'الرياض',
    currency: 'SAR',
    symbol: 'ر.س',
    flag: '🇸🇦',
    dialCode: '+966',
    decimalDigits: 2,
    baseDeliveryFee: 12,
    freeDeliveryThreshold: 120,
    hasLocalActivation: false,
  ),
  Country(
    code: 'EG',
    name: 'مصر',
    defaultCity: 'القاهرة',
    currency: 'EGP',
    symbol: 'ج.م',
    flag: '🇪🇬',
    dialCode: '+20',
    decimalDigits: 0,
    baseDeliveryFee: 35,
    freeDeliveryThreshold: 400,
    hasLocalActivation: false,
  ),
  Country(
    code: 'QA',
    name: 'قطر',
    defaultCity: 'الدوحة',
    currency: 'QAR',
    symbol: 'ر.ق',
    flag: '🇶🇦',
    dialCode: '+974',
    decimalDigits: 2,
    baseDeliveryFee: 10,
    freeDeliveryThreshold: 100,
    hasLocalActivation: false,
  ),
  Country(
    code: 'JO',
    name: 'الأردن',
    defaultCity: 'عمّان',
    currency: 'JOD',
    symbol: 'د.أ',
    flag: '🇯🇴',
    dialCode: '+962',
    decimalDigits: 2,
    baseDeliveryFee: 1.5,
    freeDeliveryThreshold: 18,
    hasLocalActivation: false,
  ),
  Country(
    code: 'OM',
    name: 'سلطنة عمان',
    defaultCity: 'مسقط',
    currency: 'OMR',
    symbol: 'ر.ع',
    flag: '🇴🇲',
    dialCode: '+968',
    decimalDigits: 2,
    baseDeliveryFee: 1.0,
    freeDeliveryThreshold: 12,
    hasLocalActivation: false,
  ),
];

/// Regional administrative geography covering all states/regions/governorates/
/// municipalities and known cities across the 6 countries.
const Map<String, List<CityEntry>> kCitiesByCountry = {
  // Sudan — all 18 states and major/secondary towns
  'SD': [
    CityEntry(name: 'بورتسودان', region: 'ولاية البحر الأحمر', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'سواكن', region: 'ولاية البحر الأحمر', countryCode: 'SD'),
    CityEntry(name: 'طوكر', region: 'ولاية البحر الأحمر', countryCode: 'SD'),
    CityEntry(name: 'هيا', region: 'ولاية البحر الأحمر', countryCode: 'SD'),
    CityEntry(name: 'جبيت', region: 'ولاية البحر الأحمر', countryCode: 'SD'),
    CityEntry(name: 'سنكات', region: 'ولاية البحر الأحمر', countryCode: 'SD'),
    CityEntry(name: 'الخرطوم', region: 'ولاية الخرطوم', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'أم درمان', region: 'ولاية الخرطوم', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'بحري', region: 'ولاية الخرطوم', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'شرق النيل', region: 'ولاية الخرطوم', countryCode: 'SD'),
    CityEntry(name: 'كرري', region: 'ولاية الخرطوم', countryCode: 'SD'),
    CityEntry(name: 'جبل أولياء', region: 'ولاية الخرطوم', countryCode: 'SD'),
    CityEntry(name: 'ود مدني', region: 'ولاية الجزيرة', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'المناقل', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'الحصاحيصا', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'الكاملين', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'رفاعة', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'تمبول', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'أم القرى', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: '24 القرشي', region: 'ولاية الجزيرة', countryCode: 'SD'),
    CityEntry(name: 'عطبرة', region: 'ولاية نهر النيل', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'الدامر', region: 'ولاية نهر النيل', countryCode: 'SD'),
    CityEntry(name: 'شندي', region: 'ولاية نهر النيل', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'بربر', region: 'ولاية نهر النيل', countryCode: 'SD'),
    CityEntry(name: 'المتمة', region: 'ولاية نهر النيل', countryCode: 'SD'),
    CityEntry(name: 'أبو حمد', region: 'ولاية نهر النيل', countryCode: 'SD'),
    CityEntry(name: 'دنقلا', region: 'الولاية الشمالية', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'كريمة', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'مروي', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'وادي حلفا', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'الدبة', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'القولد', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'عبري', region: 'الولاية الشمالية', countryCode: 'SD'),
    CityEntry(name: 'كسلا', region: 'ولاية كسلا', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'حلفا الجديدة', region: 'ولاية كسلا', countryCode: 'SD'),
    CityEntry(name: 'خشم القربة', region: 'ولاية كسلا', countryCode: 'SD'),
    CityEntry(name: 'أروما', region: 'ولاية كسلا', countryCode: 'SD'),
    CityEntry(name: 'همشكوريب', region: 'ولاية كسلا', countryCode: 'SD'),
    CityEntry(name: 'تلكوك', region: 'ولاية كسلا', countryCode: 'SD'),
    CityEntry(name: 'القضارف', region: 'ولاية القضارف', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'الفاو', region: 'ولاية القضارف', countryCode: 'SD'),
    CityEntry(name: 'الشواك', region: 'ولاية القضارف', countryCode: 'SD'),
    CityEntry(name: 'دوكة', region: 'ولاية القضارف', countryCode: 'SD'),
    CityEntry(name: 'الحواتة', region: 'ولاية القضارف', countryCode: 'SD'),
    CityEntry(name: 'سنار', region: 'ولاية سنار', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'سنجة', region: 'ولاية سنار', countryCode: 'SD'),
    CityEntry(name: 'السوكي', region: 'ولاية سنار', countryCode: 'SD'),
    CityEntry(name: 'الدندر', region: 'ولاية سنار', countryCode: 'SD'),
    CityEntry(name: 'أبو حجار', region: 'ولاية سنار', countryCode: 'SD'),
    CityEntry(name: 'كوستي', region: 'ولاية النيل الأبيض', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'ربك', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'الدويم', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'كنانة', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'تندلتي', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'القطينة', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'الجبلين', region: 'ولاية النيل الأبيض', countryCode: 'SD'),
    CityEntry(name: 'الدمازين', region: 'ولاية النيل الأزرق', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'الروصيرص', region: 'ولاية النيل الأزرق', countryCode: 'SD'),
    CityEntry(name: 'الكرمك', region: 'ولاية النيل الأزرق', countryCode: 'SD'),
    CityEntry(name: 'قيسان', region: 'ولاية النيل الأزرق', countryCode: 'SD'),
    CityEntry(name: 'باو', region: 'ولاية النيل الأزرق', countryCode: 'SD'),
    CityEntry(name: 'الأبيض', region: 'ولاية شمال كردفان', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'أم روابة', region: 'ولاية شمال كردفان', countryCode: 'SD'),
    CityEntry(name: 'الرهد', region: 'ولاية شمال كردفان', countryCode: 'SD'),
    CityEntry(name: 'بارا', region: 'ولاية شمال كردفان', countryCode: 'SD'),
    CityEntry(name: 'سودري', region: 'ولاية شمال كردفان', countryCode: 'SD'),
    CityEntry(name: 'النهود', region: 'ولاية غرب كردفان', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'الفولة', region: 'ولاية غرب كردفان', countryCode: 'SD'),
    CityEntry(name: 'بابنوسة', region: 'ولاية غرب كردفان', countryCode: 'SD'),
    CityEntry(name: 'المجلد', region: 'ولاية غرب كردفان', countryCode: 'SD'),
    CityEntry(name: 'أبيي', region: 'ولاية غرب كردفان', countryCode: 'SD'),
    CityEntry(name: 'كادوقلي', region: 'ولاية جنوب كردفان', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'الدلنج', region: 'ولاية جنوب كردفان', countryCode: 'SD'),
    CityEntry(name: 'أبو جبيهة', region: 'ولاية جنوب كردفان', countryCode: 'SD'),
    CityEntry(name: 'تلودي', region: 'ولاية جنوب كردفان', countryCode: 'SD'),
    CityEntry(name: 'الفاشر', region: 'ولاية شمال دارفور', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'كتم', region: 'ولاية شمال دارفور', countryCode: 'SD'),
    CityEntry(name: 'مليط', region: 'ولاية شمال دارفور', countryCode: 'SD'),
    CityEntry(name: 'كبيكابية', region: 'ولاية شمال دارفور', countryCode: 'SD'),
    CityEntry(name: 'الطينة', region: 'ولاية شمال دارفور', countryCode: 'SD'),
    CityEntry(name: 'نيالا', region: 'ولاية جنوب دارفور', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'برام', region: 'ولاية جنوب دارفور', countryCode: 'SD'),
    CityEntry(name: 'كاس', region: 'ولاية جنوب دارفور', countryCode: 'SD'),
    CityEntry(name: 'تلس', region: 'ولاية جنوب دارفور', countryCode: 'SD'),
    CityEntry(name: 'الجنينة', region: 'ولاية غرب دارفور', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'أدري', region: 'ولاية غرب دارفور', countryCode: 'SD'),
    CityEntry(name: 'فوربرنقا', region: 'ولاية غرب دارفور', countryCode: 'SD'),
    CityEntry(name: 'الضعين', region: 'ولاية شرق دارفور', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'عديلة', region: 'ولاية شرق دارفور', countryCode: 'SD'),
    CityEntry(name: 'زالنجي', region: 'ولاية وسط دارفور', countryCode: 'SD', isMajor: true),
    CityEntry(name: 'نرتتي', region: 'ولاية وسط دارفور', countryCode: 'SD'),
    CityEntry(name: 'قارسيلا', region: 'ولاية وسط دارفور', countryCode: 'SD'),
  ],

  // Saudi Arabia — all 13 administrative regions
  'SA': [
    CityEntry(name: 'الرياض', region: 'منطقة الرياض', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'الخرج', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'الدرعية', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'المجمعة', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'الدوادمي', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'الزلفي', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'وادي الدواسر', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'شقراء', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'حوطة بني تميم', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'الأفلاج', region: 'منطقة الرياض', countryCode: 'SA'),
    CityEntry(name: 'جدة', region: 'منطقة مكة المكرمة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'مكة المكرمة', region: 'منطقة مكة المكرمة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'الطائف', region: 'منطقة مكة المكرمة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'رابغ', region: 'منطقة مكة المكرمة', countryCode: 'SA'),
    CityEntry(name: 'القنفذة', region: 'منطقة مكة المكرمة', countryCode: 'SA'),
    CityEntry(name: 'الليث', region: 'منطقة مكة المكرمة', countryCode: 'SA'),
    CityEntry(name: 'المدينة المنورة', region: 'منطقة المدينة المنورة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'ينبع', region: 'منطقة المدينة المنورة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'العلا', region: 'منطقة المدينة المنورة', countryCode: 'SA'),
    CityEntry(name: 'بدر', region: 'منطقة المدينة المنورة', countryCode: 'SA'),
    CityEntry(name: 'خيبر', region: 'منطقة المدينة المنورة', countryCode: 'SA'),
    CityEntry(name: 'الدمام', region: 'المنطقة الشرقية', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'الخبر', region: 'المنطقة الشرقية', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'الظهران', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'الأحساء (الهفوف)', region: 'المنطقة الشرقية', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'الجبيل', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'القطيف', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'حفر الباطن', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'الخفجي', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'رأس تنورة', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'بقيق', region: 'المنطقة الشرقية', countryCode: 'SA'),
    CityEntry(name: 'بريدة', region: 'منطقة القصيم', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'عنيزة', region: 'منطقة القصيم', countryCode: 'SA'),
    CityEntry(name: 'الرس', region: 'منطقة القصيم', countryCode: 'SA'),
    CityEntry(name: 'البكيرية', region: 'منطقة القصيم', countryCode: 'SA'),
    CityEntry(name: 'المذنب', region: 'منطقة القصيم', countryCode: 'SA'),
    CityEntry(name: 'أبها', region: 'منطقة عسير', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'خميس مشيط', region: 'منطقة عسير', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'بيشة', region: 'منطقة عسير', countryCode: 'SA'),
    CityEntry(name: 'محايل عسير', region: 'منطقة عسير', countryCode: 'SA'),
    CityEntry(name: 'النماص', region: 'منطقة عسير', countryCode: 'SA'),
    CityEntry(name: 'تبوك', region: 'منطقة تبوك', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'ضباء', region: 'منطقة تبوك', countryCode: 'SA'),
    CityEntry(name: 'الوجه', region: 'منطقة تبوك', countryCode: 'SA'),
    CityEntry(name: 'أملج', region: 'منطقة تبوك', countryCode: 'SA'),
    CityEntry(name: 'حقل', region: 'منطقة تبوك', countryCode: 'SA'),
    CityEntry(name: 'حائل', region: 'منطقة حائل', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'بقعاء', region: 'منطقة حائل', countryCode: 'SA'),
    CityEntry(name: 'الغزالة', region: 'منطقة حائل', countryCode: 'SA'),
    CityEntry(name: 'عرعر', region: 'منطقة الحدود الشمالية', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'رفحاء', region: 'منطقة الحدود الشمالية', countryCode: 'SA'),
    CityEntry(name: 'طريف', region: 'منطقة الحدود الشمالية', countryCode: 'SA'),
    CityEntry(name: 'جازان', region: 'منطقة جازان', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'صبيا', region: 'منطقة جازان', countryCode: 'SA'),
    CityEntry(name: 'أبو عريش', region: 'منطقة جازان', countryCode: 'SA'),
    CityEntry(name: 'صامطة', region: 'منطقة جازان', countryCode: 'SA'),
    CityEntry(name: 'نجران', region: 'منطقة نجران', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'شرورة', region: 'منطقة نجران', countryCode: 'SA'),
    CityEntry(name: 'الباحة', region: 'منطقة الباحة', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'بلجرشي', region: 'منطقة الباحة', countryCode: 'SA'),
    CityEntry(name: 'سكاكا', region: 'منطقة الجوف', countryCode: 'SA', isMajor: true),
    CityEntry(name: 'القريات', region: 'منطقة الجوف', countryCode: 'SA'),
    CityEntry(name: 'دومة الجندل', region: 'منطقة الجوف', countryCode: 'SA'),
  ],

  // Egypt — all 27 governorates
  'EG': [
    CityEntry(name: 'القاهرة', region: 'محافظة القاهرة', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'القاهرة الجديدة (التجمع)', region: 'محافظة القاهرة', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'مدينة نصر', region: 'محافظة القاهرة', countryCode: 'EG'),
    CityEntry(name: 'المعادي', region: 'محافظة القاهرة', countryCode: 'EG'),
    CityEntry(name: 'مصر الجديدة', region: 'محافظة القاهرة', countryCode: 'EG'),
    CityEntry(name: 'حلوان', region: 'محافظة القاهرة', countryCode: 'EG'),
    CityEntry(name: 'الشروق', region: 'محافظة القاهرة', countryCode: 'EG'),
    CityEntry(name: 'العبور', region: 'محافظة القليوبية', countryCode: 'EG'),
    CityEntry(name: 'الجيزة', region: 'محافظة الجيزة', countryCode: 'EG', isMajor: true),
    CityEntry(name: '6 أكتوبر', region: 'محافظة الجيزة', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'الشيخ زايد', region: 'محافظة الجيزة', countryCode: 'EG'),
    CityEntry(name: 'الدقي والمهندسين', region: 'محافظة الجيزة', countryCode: 'EG'),
    CityEntry(name: 'فيصل والهرم', region: 'محافظة الجيزة', countryCode: 'EG'),
    CityEntry(name: 'البدرشين', region: 'محافظة الجيزة', countryCode: 'EG'),
    CityEntry(name: 'الإسكندرية', region: 'محافظة الإسكندرية', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'برج العرب', region: 'محافظة الإسكندرية', countryCode: 'EG'),
    CityEntry(name: 'سموحة', region: 'محافظة الإسكندرية', countryCode: 'EG'),
    CityEntry(name: 'بنها', region: 'محافظة القليوبية', countryCode: 'EG'),
    CityEntry(name: 'شبرا الخيمة', region: 'محافظة القليوبية', countryCode: 'EG'),
    CityEntry(name: 'المنصورة', region: 'محافظة الدقهلية', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'ميت غمر', region: 'محافظة الدقهلية', countryCode: 'EG'),
    CityEntry(name: 'الزقازيق', region: 'محافظة الشرقية', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'العاشر من رمضان', region: 'محافظة الشرقية', countryCode: 'EG'),
    CityEntry(name: 'بلبيس', region: 'محافظة الشرقية', countryCode: 'EG'),
    CityEntry(name: 'طنطا', region: 'محافظة الغربية', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'المحلة الكبرى', region: 'محافظة الغربية', countryCode: 'EG'),
    CityEntry(name: 'شبين الكوم', region: 'محافظة المنوفية', countryCode: 'EG'),
    CityEntry(name: 'مدينة السادات', region: 'محافظة المنوفية', countryCode: 'EG'),
    CityEntry(name: 'دمنهور', region: 'محافظة البحيرة', countryCode: 'EG'),
    CityEntry(name: 'كفر الدوار', region: 'محافظة البحيرة', countryCode: 'EG'),
    CityEntry(name: 'كفر الشيخ', region: 'محافظة كفر الشيخ', countryCode: 'EG'),
    CityEntry(name: 'دسوق', region: 'محافظة كفر الشيخ', countryCode: 'EG'),
    CityEntry(name: 'دمياط', region: 'محافظة دمياط', countryCode: 'EG'),
    CityEntry(name: 'دمياط الجديدة', region: 'محافظة دمياط', countryCode: 'EG'),
    CityEntry(name: 'بورسعيد', region: 'محافظة بورسعيد', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'الإسماعيلية', region: 'محافظة الإسماعيلية', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'السويس', region: 'محافظة السويس', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'الفيوم', region: 'محافظة الفيوم', countryCode: 'EG'),
    CityEntry(name: 'بني سويف', region: 'محافظة بني سويف', countryCode: 'EG'),
    CityEntry(name: 'المنيا', region: 'محافظة المنيا', countryCode: 'EG'),
    CityEntry(name: 'ملوي', region: 'محافظة المنيا', countryCode: 'EG'),
    CityEntry(name: 'أسيوط', region: 'محافظة أسيوط', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'سوهاج', region: 'محافظة سوهاج', countryCode: 'EG'),
    CityEntry(name: 'قنا', region: 'محافظة قنا', countryCode: 'EG'),
    CityEntry(name: 'نجع حمادي', region: 'محافظة قنا', countryCode: 'EG'),
    CityEntry(name: 'الأقصر', region: 'محافظة الأقصر', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'أسوان', region: 'محافظة أسوان', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'إدفو', region: 'محافظة أسوان', countryCode: 'EG'),
    CityEntry(name: 'الغردقة', region: 'محافظة البحر الأحمر', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'سفاجا', region: 'محافظة البحر الأحمر', countryCode: 'EG'),
    CityEntry(name: 'مرسى علم', region: 'محافظة البحر الأحمر', countryCode: 'EG'),
    CityEntry(name: 'مرسى مطروح', region: 'محافظة مطروح', countryCode: 'EG'),
    CityEntry(name: 'العلمين الجديدة', region: 'محافظة مطروح', countryCode: 'EG'),
    CityEntry(name: 'الخارجة', region: 'محافظة الوادي الجديد', countryCode: 'EG'),
    CityEntry(name: 'الداخلة', region: 'محافظة الوادي الجديد', countryCode: 'EG'),
    CityEntry(name: 'العريش', region: 'محافظة شمال سيناء', countryCode: 'EG'),
    CityEntry(name: 'الطور', region: 'محافظة جنوب سيناء', countryCode: 'EG'),
    CityEntry(name: 'شرم الشيخ', region: 'محافظة جنوب سيناء', countryCode: 'EG', isMajor: true),
    CityEntry(name: 'دهب', region: 'محافظة جنوب سيناء', countryCode: 'EG'),
  ],

  // Qatar — all 8 municipalities & key cities/districts
  'QA': [
    CityEntry(name: 'الدوحة', region: 'بلدية الدوحة', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'السد', region: 'بلدية الدوحة', countryCode: 'QA'),
    CityEntry(name: 'اللؤلؤة', region: 'بلدية الدوحة', countryCode: 'QA'),
    CityEntry(name: 'الدفنة (الخليج الغربي)', region: 'بلدية الدوحة', countryCode: 'QA'),
    CityEntry(name: 'مشيرب', region: 'بلدية الدوحة', countryCode: 'QA'),
    CityEntry(name: 'المطار القديم', region: 'بلدية الدوحة', countryCode: 'QA'),
    CityEntry(name: 'الريان', region: 'بلدية الريان', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'العزيزية', region: 'بلدية الريان', countryCode: 'QA'),
    CityEntry(name: 'معيذر', region: 'بلدية الريان', countryCode: 'QA'),
    CityEntry(name: 'الغرافة', region: 'بلدية الريان', countryCode: 'QA'),
    CityEntry(name: 'أبو هامور', region: 'بلدية الريان', countryCode: 'QA'),
    CityEntry(name: 'الوكرة', region: 'بلدية الوكرة', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'الوكير', region: 'بلدية الوكرة', countryCode: 'QA'),
    CityEntry(name: 'مسيعيد', region: 'بلدية الوكرة', countryCode: 'QA'),
    CityEntry(name: 'لوسيل', region: 'بلدية الضعاين', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'الضعاين', region: 'بلدية الضعاين', countryCode: 'QA'),
    CityEntry(name: 'أم صلال محمد', region: 'بلدية أم صلال', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'أم صلال علي', region: 'بلدية أم صلال', countryCode: 'QA'),
    CityEntry(name: 'الخريطيات', region: 'بلدية أم صلال', countryCode: 'QA'),
    CityEntry(name: 'الخور', region: 'بلدية الخور والذخيرة', countryCode: 'QA', isMajor: true),
    CityEntry(name: 'الذخيرة', region: 'بلدية الخور والذخيرة', countryCode: 'QA'),
    CityEntry(name: 'رأس لفان', region: 'بلدية الخور والذخيرة', countryCode: 'QA'),
    CityEntry(name: 'مدينة الشمال', region: 'بلدية الشمال', countryCode: 'QA'),
    CityEntry(name: 'الرويس', region: 'بلدية الشمال', countryCode: 'QA'),
    CityEntry(name: 'الشحانية', region: 'بلدية الشحانية', countryCode: 'QA'),
    CityEntry(name: 'دخان', region: 'بلدية الشحانية', countryCode: 'QA'),
  ],

  // Jordan — all 12 governorates
  'JO': [
    CityEntry(name: 'عمّان', region: 'محافظة العاصمة', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'عبدون', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'الجبيهة', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'صويلح', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'مرج الحمام', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'ماركا', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'القويسمة', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'سحاب', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'ناعور', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'وادي السير', region: 'محافظة العاصمة', countryCode: 'JO'),
    CityEntry(name: 'الزرقاء', region: 'محافظة الزرقاء', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'الرصيفة', region: 'محافظة الزرقاء', countryCode: 'JO'),
    CityEntry(name: 'الهاشمية', region: 'محافظة الزرقاء', countryCode: 'JO'),
    CityEntry(name: 'الأزرق', region: 'محافظة الزرقاء', countryCode: 'JO'),
    CityEntry(name: 'إربد', region: 'محافظة إربد', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'الرمثا', region: 'محافظة إربد', countryCode: 'JO'),
    CityEntry(name: 'بني كنانة', region: 'محافظة إربد', countryCode: 'JO'),
    CityEntry(name: 'دير أبي سعيد', region: 'محافظة إربد', countryCode: 'JO'),
    CityEntry(name: 'السلط', region: 'محافظة البلقاء', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'الفحيص', region: 'محافظة البلقاء', countryCode: 'JO'),
    CityEntry(name: 'عين الباشا', region: 'محافظة البلقاء', countryCode: 'JO'),
    CityEntry(name: 'دير علا', region: 'محافظة البلقاء', countryCode: 'JO'),
    CityEntry(name: 'مأدبا', region: 'محافظة مأدبا', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'ذيبان', region: 'محافظة مأدبا', countryCode: 'JO'),
    CityEntry(name: 'جرش', region: 'محافظة جرش', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'عجلون', region: 'محافظة عجلون', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'كفرنجة', region: 'محافظة عجلون', countryCode: 'JO'),
    CityEntry(name: 'المفرق', region: 'محافظة المفرق', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'الرويشد', region: 'محافظة المفرق', countryCode: 'JO'),
    CityEntry(name: 'الكرك', region: 'محافظة الكرك', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'مؤتة', region: 'محافظة الكرك', countryCode: 'JO'),
    CityEntry(name: 'المزار الجنوبي', region: 'محافظة الكرك', countryCode: 'JO'),
    CityEntry(name: 'الطفيلة', region: 'محافظة الطفيلة', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'بصيرا', region: 'محافظة الطفيلة', countryCode: 'JO'),
    CityEntry(name: 'معان', region: 'محافظة معان', countryCode: 'JO', isMajor: true),
    CityEntry(name: 'البتراء (وادي موسى)', region: 'محافظة معان', countryCode: 'JO'),
    CityEntry(name: 'الشوبك', region: 'محافظة معان', countryCode: 'JO'),
    CityEntry(name: 'العقبة', region: 'محافظة العقبة', countryCode: 'JO', isMajor: true),
  ],

  // Oman — all 11 governorates
  'OM': [
    CityEntry(name: 'مسقط', region: 'محافظة مسقط', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'السيب', region: 'محافظة مسقط', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'بوشر', region: 'محافظة مسقط', countryCode: 'OM'),
    CityEntry(name: 'مطرح', region: 'محافظة مسقط', countryCode: 'OM'),
    CityEntry(name: 'العامرات', region: 'محافظة مسقط', countryCode: 'OM'),
    CityEntry(name: 'قريات', region: 'محافظة مسقط', countryCode: 'OM'),
    CityEntry(name: 'المعبيلة', region: 'محافظة مسقط', countryCode: 'OM'),
    CityEntry(name: 'صلالة', region: 'محافظة ظفار', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'طاقة', region: 'محافظة ظفار', countryCode: 'OM'),
    CityEntry(name: 'مرباط', region: 'محافظة ظفار', countryCode: 'OM'),
    CityEntry(name: 'ثمريت', region: 'محافظة ظفار', countryCode: 'OM'),
    CityEntry(name: 'رخيوت', region: 'محافظة ظفار', countryCode: 'OM'),
    CityEntry(name: 'صحار', region: 'محافظة شمال الباطنة', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'صحم', region: 'محافظة شمال الباطنة', countryCode: 'OM'),
    CityEntry(name: 'السويق', region: 'محافظة شمال الباطنة', countryCode: 'OM'),
    CityEntry(name: 'الخابورة', region: 'محافظة شمال الباطنة', countryCode: 'OM'),
    CityEntry(name: 'شناص', region: 'محافظة شمال الباطنة', countryCode: 'OM'),
    CityEntry(name: 'لوى', region: 'محافظة شمال الباطنة', countryCode: 'OM'),
    CityEntry(name: 'الرستاق', region: 'محافظة جنوب الباطنة', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'بركاء', region: 'محافظة جنوب الباطنة', countryCode: 'OM'),
    CityEntry(name: 'المصنعة', region: 'محافظة جنوب الباطنة', countryCode: 'OM'),
    CityEntry(name: 'نخل', region: 'محافظة جنوب الباطنة', countryCode: 'OM'),
    CityEntry(name: 'وادي المعاول', region: 'محافظة جنوب الباطنة', countryCode: 'OM'),
    CityEntry(name: 'نزوى', region: 'محافظة الداخلية', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'بهلاء', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'سمائل', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'إزكي', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'بدبد', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'منح', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'أدم', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'الحمراء', region: 'محافظة الداخلية', countryCode: 'OM'),
    CityEntry(name: 'صور', region: 'محافظة جنوب الشرقية', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'جعلان بني بو علي', region: 'محافظة جنوب الشرقية', countryCode: 'OM'),
    CityEntry(name: 'جعلان بني بو حسن', region: 'محافظة جنوب الشرقية', countryCode: 'OM'),
    CityEntry(name: 'الكامل والوافي', region: 'محافظة جنوب الشرقية', countryCode: 'OM'),
    CityEntry(name: 'مصيرة', region: 'محافظة جنوب الشرقية', countryCode: 'OM'),
    CityEntry(name: 'إبراء', region: 'محافظة شمال الشرقية', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'المضيبي', region: 'محافظة شمال الشرقية', countryCode: 'OM'),
    CityEntry(name: 'بدية', region: 'محافظة شمال الشرقية', countryCode: 'OM'),
    CityEntry(name: 'القابل', region: 'محافظة شمال الشرقية', countryCode: 'OM'),
    CityEntry(name: 'عبري', region: 'محافظة الظاهرة', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'ينقل', region: 'محافظة الظاهرة', countryCode: 'OM'),
    CityEntry(name: 'ضنك', region: 'محافظة الظاهرة', countryCode: 'OM'),
    CityEntry(name: 'البريمي', region: 'محافظة البريمي', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'محضة', region: 'محافظة البريمي', countryCode: 'OM'),
    CityEntry(name: 'خصب', region: 'محافظة مسندم', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'دبا', region: 'محافظة مسندم', countryCode: 'OM'),
    CityEntry(name: 'بخاء', region: 'محافظة مسندم', countryCode: 'OM'),
    CityEntry(name: 'هيماء', region: 'محافظة الوسطى', countryCode: 'OM', isMajor: true),
    CityEntry(name: 'الدقم', region: 'محافظة الوسطى', countryCode: 'OM'),
    CityEntry(name: 'محوت', region: 'محافظة الوسطى', countryCode: 'OM'),
    CityEntry(name: 'الجازر', region: 'محافظة الوسطى', countryCode: 'OM'),
  ],
};

Country countryByCode(String code) {
  return kCountries.firstWhere(
    (c) => c.code == code,
    orElse: () => kCountries.first,
  );
}

List<CityEntry> citiesForCountry(String countryCode) {
  final list = kCitiesByCountry[countryCode] ?? const <CityEntry>[];
  final sorted = List<CityEntry>.from(list)
    ..sort((a, b) {
      if (a.isMajor != b.isMajor) return a.isMajor ? -1 : 1;
      final reg = a.region.compareTo(b.region);
      if (reg != 0) return reg;
      return a.name.compareTo(b.name);
    });
  return sorted;
}

List<CityEntry> searchCities(String countryCode, String query) {
  final cities = citiesForCountry(countryCode);
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return cities;
  return cities
      .where(
        (c) =>
            c.name.toLowerCase().contains(q) ||
            c.region.toLowerCase().contains(q),
      )
      .toList();
}
