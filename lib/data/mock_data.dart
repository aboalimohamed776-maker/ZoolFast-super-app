import 'package:flutter/material.dart';
import '../models/models.dart';

const String kFounderPhone = '+249 124 058 142';
const double kInternationalCommissionRate = 0.15;

const List<Country> kCountries = [
  Country(
    code: 'SD',
    name: 'السودان',
    city: 'بورتسودان',
    currency: 'SDG',
    symbol: 'جنيه',
    flag: '🇸🇩',
    rateFromUsd: 2600,
    roundTo: 500,
    hasLocalActivation: true,
  ),
  Country(
    code: 'SA',
    name: 'السعودية',
    city: 'الرياض',
    currency: 'SAR',
    symbol: 'ر.س',
    flag: '🇸🇦',
    rateFromUsd: 3.75,
    roundTo: 1,
    hasLocalActivation: false,
  ),
  Country(
    code: 'EG',
    name: 'مصر',
    city: 'القاهرة',
    currency: 'EGP',
    symbol: 'ج.م',
    flag: '🇪🇬',
    rateFromUsd: 49,
    roundTo: 5,
    hasLocalActivation: false,
  ),
  Country(
    code: 'AE',
    name: 'الإمارات',
    city: 'دبي',
    currency: 'AED',
    symbol: 'د.إ',
    flag: '🇦🇪',
    rateFromUsd: 3.67,
    roundTo: 1,
    hasLocalActivation: false,
  ),
  Country(
    code: 'QA',
    name: 'قطر',
    city: 'الدوحة',
    currency: 'QAR',
    symbol: 'ر.ق',
    flag: '🇶🇦',
    rateFromUsd: 3.64,
    roundTo: 1,
    hasLocalActivation: false,
  ),
];

const List<CategoryItem> kCategories = [
  CategoryItem(
    id: 'restaurants',
    name: 'مطاعم',
    subtitle: 'وجبات ساخنة ومشويات',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFEA580C),
  ),
  CategoryItem(
    id: 'supermarket',
    name: 'سوبرماركت',
    subtitle: 'مقاضي وتموين يومي',
    icon: Icons.shopping_basket_rounded,
    color: Color(0xFF15803D),
  ),
  CategoryItem(
    id: 'pharmacy',
    name: 'صيدلية',
    subtitle: 'أدوية وعناية صحية',
    icon: Icons.local_pharmacy_rounded,
    color: Color(0xFF1D4ED8),
  ),
  CategoryItem(
    id: 'produce',
    name: 'خضار',
    subtitle: 'طازج من السوق مباشرة',
    icon: Icons.eco_rounded,
    color: Color(0xFF4D7C0F),
  ),
  CategoryItem(
    id: 'bankak',
    name: 'بنكك تحويل',
    subtitle: 'تحويلات وسداد سريع',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF6D28D9),
  ),
  CategoryItem(
    id: 'cash',
    name: 'كاش',
    subtitle: 'خدمات نقدية وتحصيل',
    icon: Icons.payments_rounded,
    color: Color(0xFFD62828),
  ),
];

const List<PaymentMethod> kPaymentMethods = [
  PaymentMethod(
    id: 'bankak',
    label: 'بنكك (Bankak)',
    subtitle: 'تحويل فوري مع تفعيل أسبوعي للمتاجر',
    icon: Icons.account_balance_rounded,
    sudanOnly: true,
    accountHint: 'أرفق رقم عملية بنكك عند التأكيد',
  ),
  PaymentMethod(
    id: 'fawry',
    label: 'فوري (Fawry)',
    subtitle: 'سداد إلكتروني سريع داخل السودان',
    icon: Icons.qr_code_2_rounded,
    sudanOnly: true,
    accountHint: 'أدخل رمز مرجع فوري للتسوية',
  ),
  PaymentMethod(
    id: 'ocash',
    label: 'أوكاش (Ocash)',
    subtitle: 'دفع عبر محفظة أوكاش بكل سهولة',
    icon: Icons.phone_android_rounded,
    sudanOnly: true,
    accountHint: 'تأكيد التحويل من رقم أوكاش المسجّل',
  ),
  PaymentMethod(
    id: 'card',
    label: 'بطاقة بنكية (Visa / Mastercard)',
    subtitle: 'دفع إلكتروني محاكي · عمولة تشغيل 15%',
    icon: Icons.credit_card_rounded,
    sudanOnly: false,
  ),
  PaymentMethod(
    id: 'wallet',
    label: 'محفظة رقمية',
    subtitle: 'Apple Pay / محفظة محلية · عمولة 15%',
    icon: Icons.wallet_rounded,
    sudanOnly: false,
  ),
];

const List<Shop> kShops = [
  Shop(
    id: 'blue-nile-restaurant',
    name: 'مطعم النيل الأزرق',
    categoryId: 'restaurants',
    rating: 4.9,
    deliveryMinutes: 25,
    image: 'https://picsum.photos/seed/zool-restaurant/800/520',
    description: 'أكلات سودانية أصيلة ومشويات طازجة يومياً',
    isFeatured: true,
    products: [
      Product(
        id: 'bn-1',
        name: 'وجبة شية مشوية خاصة',
        description: 'لحم ضأن متبّل مع سلطة دكوة وخبز طازج',
        baseUsdPrice: 6.5,
        tag: 'الأكثر طلباً',
      ),
      Product(
        id: 'bn-2',
        name: 'صينية ZoolFast العائلية',
        description: 'مشويات مشكلة تكفي 4 أشخاص مع مقبلات وعصائر',
        baseUsdPrice: 18.0,
        tag: 'عرض عائلي',
      ),
      Product(
        id: 'bn-3',
        name: 'فراخ مشوية على الفحم',
        description: 'دجاجة كاملة مع بطاطس محمرة وثومية',
        baseUsdPrice: 7.5,
      ),
    ],
  ),
  Shop(
    id: 'red-sea-grill',
    name: 'مشاوي البحر الأحمر',
    categoryId: 'restaurants',
    rating: 4.7,
    deliveryMinutes: 30,
    image: 'https://picsum.photos/seed/zool-grill/800/520',
    description: 'مأكولات بحرية طازجة وسمك مشوي يومياً',
    products: [
      Product(
        id: 'rs-1',
        name: 'سمك بلطي مشوي بالخلطة',
        description: 'مع أرز صيادية وسلطة طحينة',
        baseUsdPrice: 8.0,
        tag: 'طازج اليوم',
      ),
      Product(
        id: 'rs-2',
        name: 'ساندويتش جمبري مقرمش',
        description: 'خبز بريوش مع صوص حار خفيف وبطاطس',
        baseUsdPrice: 5.5,
      ),
    ],
  ),
  Shop(
    id: 'port-supermarket',
    name: 'سوبرماركت الميناء',
    categoryId: 'supermarket',
    rating: 4.8,
    deliveryMinutes: 20,
    image: 'https://picsum.photos/seed/zool-market/800/520',
    description: 'كل مستلزمات البيت والمواد الغذائية الأساسية',
    isFeatured: true,
    products: [
      Product(
        id: 'pm-1',
        name: 'سلة التموين الأسبوعي',
        description: 'أرز، سكر، دقيق، زيت طعام، وصلصة طماطم',
        baseUsdPrice: 14.5,
        tag: 'الأكثر توفيراً',
      ),
      Product(
        id: 'pm-2',
        name: 'كرتونة مياه معدنية (12 عبوة)',
        description: 'عبوات 1.5 لتر مبردة وجاهزة للتوصيل',
        baseUsdPrice: 3.5,
      ),
      Product(
        id: 'pm-3',
        name: 'باقة إفطار الصباح',
        description: 'جبن، حليب، شاي، قهوة، ومخبوزات طازجة',
        baseUsdPrice: 6.0,
      ),
    ],
  ),
  Shop(
    id: 'baraka-mart',
    name: 'ماركت البركة السريع',
    categoryId: 'supermarket',
    rating: 4.6,
    deliveryMinutes: 22,
    image: 'https://picsum.photos/seed/zool-mart/800/520',
    description: 'توصيل فوري للمستلزمات اليومية والمنظفات',
    products: [
      Product(
        id: 'bm-1',
        name: 'باقة المنظفات المنزلية',
        description: 'مسحوق غسيل، سائل صحون، ومعقم أرضيات',
        baseUsdPrice: 9.0,
      ),
      Product(
        id: 'bm-2',
        name: 'صندوق تسالي وعصائر',
        description: 'مجموعة متنوعة من البسكويت والعصائر الطبيعية',
        baseUsdPrice: 5.0,
      ),
    ],
  ),
  Shop(
    id: 'shifa-pharmacy',
    name: 'صيدلية الشفاء',
    categoryId: 'pharmacy',
    rating: 4.9,
    deliveryMinutes: 18,
    image: 'https://picsum.photos/seed/zool-pharmacy/800/520',
    description: 'خدمة صيدلانية سريعة ومستحضرات عناية موثوقة',
    isFeatured: true,
    products: [
      Product(
        id: 'sp-1',
        name: 'حقيبة الإسعافات الأولية',
        description: 'ضمادات، مطهر، مسكن، وميزان حرارة رقمي',
        baseUsdPrice: 11.0,
        tag: 'ضروري للمنزل',
      ),
      Product(
        id: 'sp-2',
        name: 'فيتامين سي + زنك فوار',
        description: 'لدعم المناعة اليومية (20 قرصاً)',
        baseUsdPrice: 4.5,
      ),
      Product(
        id: 'sp-3',
        name: 'باقة العناية بالبشرة والشمس',
        description: 'واقي شمس SPF 50 مع مرطب خفيف',
        baseUsdPrice: 8.5,
      ),
    ],
  ),
  Shop(
    id: 'portsudan-fresh',
    name: 'خيرات السوق الطازجة',
    categoryId: 'produce',
    rating: 4.7,
    deliveryMinutes: 28,
    image: 'https://picsum.photos/seed/zool-vegetables/800/520',
    description: 'خضار وفواكه مختارة يومياً من المزرعة إلى بابك',
    products: [
      Product(
        id: 'pf-1',
        name: 'بوكس الخضار اليومي (5 كجم)',
        description: 'طماطم، بصل، بطاطس، خيار، وليمون طازج',
        baseUsdPrice: 5.5,
        tag: 'قطاف اليوم',
      ),
      Product(
        id: 'pf-2',
        name: 'سلة الفواكه الموسمية',
        description: 'موز، مانجو، برتقال، وتفاح منتقى بعناية',
        baseUsdPrice: 7.0,
      ),
      Product(
        id: 'pf-3',
        name: 'باقة الورقيات والبهارات',
        description: 'جرجير، كزبرة، نعناع، وفلفل أخضر',
        baseUsdPrice: 2.0,
      ),
    ],
  ),
  Shop(
    id: 'zool-bankak',
    name: 'ZoolFast Bankak',
    categoryId: 'bankak',
    rating: 4.9,
    deliveryMinutes: 10,
    image: 'https://picsum.photos/seed/zool-bankak/800/520',
    description: 'خدمات التحويل الفوري وتفعيل اشتراكات المتاجر الأسبوعية',
    products: [
      Product(
        id: 'zb-1',
        name: 'تفعيل متجر أسبوعي عبر بنكك',
        description: 'باقة الظهور والأولوية داخل التطبيق لمدة 7 أيام',
        baseUsdPrice: 4.0,
        tag: 'للتجار',
      ),
      Product(
        id: 'zb-2',
        name: 'تحويل وسداد فواتير سريع',
        description: 'تنفيذ موثّق مع إيصال رقمي فوري',
        baseUsdPrice: 1.5,
      ),
    ],
  ),
  Shop(
    id: 'cash-express',
    name: 'كاش إكسبرس',
    categoryId: 'cash',
    rating: 4.6,
    deliveryMinutes: 15,
    image: 'https://picsum.photos/seed/zool-cash/800/520',
    description: 'تسليم وتحصيل نقدي آمن مع مندوب معتمد',
    products: [
      Product(
        id: 'ce-1',
        name: 'خدمة تحصيل مبلغ عند التسليم',
        description: 'رسوم تنفيذ موثّقة داخل المدينة',
        baseUsdPrice: 2.0,
      ),
      Product(
        id: 'ce-2',
        name: 'مندوب كاش خاص لمشوار واحد',
        description: 'توصيل واستلام إيصال فوري خلال دقائق',
        baseUsdPrice: 3.0,
      ),
    ],
  ),
];

List<PaymentMethod> paymentMethodsForCountry(Country country) {
  return kPaymentMethods
      .where((m) => country.hasLocalActivation ? m.sudanOnly : !m.sudanOnly)
      .toList();
}

CategoryItem categoryById(String id) {
  return kCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kCategories.first,
  );
}

Country countryByCode(String code) {
  return kCountries.firstWhere(
    (c) => c.code == code,
    orElse: () => kCountries.first,
  );
}
