import 'package:flutter/material.dart';
import '../models/models.dart';
import 'geography_data.dart';

const String kFounderPhone = '+249 124 058 142';
const List<String> kAllCountries = ['SD', 'SA', 'EG', 'QA', 'JO', 'OM'];

/// Eight official customer categories required in ZOOLFAST v0.7.0.
const List<CategoryItem> kCategories = [
  CategoryItem(
    id: 'restaurants',
    name: 'المطاعم',
    subtitle: 'وجبات ساخنة ومشويات',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFEA580C),
  ),
  CategoryItem(
    id: 'supermarket',
    name: 'السوبرماركت',
    subtitle: 'مقاضي وتموين يومي',
    icon: Icons.shopping_basket_rounded,
    color: Color(0xFF15803D),
  ),
  CategoryItem(
    id: 'pharmacy',
    name: 'الصيدليات',
    subtitle: 'أدوية وعناية صحية',
    icon: Icons.local_pharmacy_rounded,
    color: Color(0xFF1D4ED8),
  ),
  CategoryItem(
    id: 'produce',
    name: 'الخضار والفواكه',
    subtitle: 'طازج من السوق مباشرة',
    icon: Icons.eco_rounded,
    color: Color(0xFF4D7C0F),
  ),
  CategoryItem(
    id: 'bakery',
    name: 'المخابز والحلويات',
    subtitle: 'خبز طازج وحلويات شرقية',
    icon: Icons.bakery_dining_rounded,
    color: Color(0xFFB45309),
  ),
  CategoryItem(
    id: 'clothing',
    name: 'الملابس',
    subtitle: 'أزياء رجالية ونسائية وأطفال',
    icon: Icons.checkroom_rounded,
    color: Color(0xFF9333EA),
  ),
  CategoryItem(
    id: 'electronics',
    name: 'الإلكترونيات',
    subtitle: 'هواتف وإكسسوارات أصلية',
    icon: Icons.devices_rounded,
    color: Color(0xFF0F766E),
  ),
  CategoryItem(
    id: 'general',
    name: 'المتاجر المتنوعة',
    subtitle: 'هدايا ومستلزمات يومية',
    icon: Icons.storefront_rounded,
    color: Color(0xFFD62828),
  ),
];

/// Payment methods strictly labeled with honest availability/verification status.
const List<PaymentMethod> kPaymentMethods = [
  PaymentMethod(
    id: 'bankak',
    label: 'بنكك (Bankak)',
    subtitle: 'تحويل محلي — يُسجَّل بانتظار التحقق من رقم العملية',
    statusLabel: 'يحتاج تحقق',
    icon: Icons.account_balance_rounded,
    countries: ['SD'],
    requiresVerification: true,
    isAvailable: true,
    accountHint: 'أدخل رقم عملية بنكك للتحقق (مطلوب للتوثيق)',
  ),
  PaymentMethod(
    id: 'fawry',
    label: 'فوري (Fawry)',
    subtitle: 'سداد محلي داخل السودان — بانتظار التحقق من المرجع',
    statusLabel: 'يحتاج تحقق',
    icon: Icons.qr_code_2_rounded,
    countries: ['SD'],
    requiresVerification: true,
    isAvailable: true,
    accountHint: 'أدخل رمز مرجع فوري',
  ),
  PaymentMethod(
    id: 'ocash',
    label: 'أوكاش (Ocash)',
    subtitle: 'محفظة أوكاش — بانتظار التحقق من رقم التحويل',
    statusLabel: 'يحتاج تحقق',
    icon: Icons.phone_android_rounded,
    countries: ['SD'],
    requiresVerification: true,
    isAvailable: true,
    accountHint: 'أدخل رقم معاملة أوكاش',
  ),
  PaymentMethod(
    id: 'cod',
    label: 'الدفع عند الاستلام',
    subtitle: 'ادفع نقداً للمندوب عند استلام طلبك',
    statusLabel: 'متاح الآن',
    icon: Icons.payments_outlined,
    countries: kAllCountries,
    requiresVerification: false,
    isAvailable: true,
  ),
  PaymentMethod(
    id: 'online_card',
    label: 'بطاقة بنكية (Visa / Mastercard)',
    subtitle: 'غير مفعّل بعد — يتطلب ربط بوابة دفع رسمية واجتياز الاختبار',
    statusLabel: 'قيد التفعيل',
    icon: Icons.credit_card_rounded,
    countries: ['SA', 'EG', 'QA', 'JO', 'OM'],
    requiresVerification: true,
    isAvailable: false,
  ),
];

const List<Coupon> kCoupons = [
  Coupon(
    code: 'ZOOL10',
    title: 'خصم 10% على طلبك',
    description: 'خصم فوري على جميع التصنيفات للطلبات المؤهلة.',
    percentOff: 10,
    minOrderByCountry: {
      'SD': 10000,
      'SA': 40,
      'EG': 150,
      'QA': 35,
      'JO': 6,
      'OM': 5,
    },
  ),
  Coupon(
    code: 'FREEDEL',
    title: 'توصيل مجاني',
    description: 'إعفاء كامل من رسوم التوصيل لمرة واحدة.',
    freeDelivery: true,
    minOrderByCountry: {
      'SD': 8000,
      'SA': 30,
      'EG': 120,
      'QA': 25,
      'JO': 5,
      'OM': 4,
    },
  ),
  Coupon(
    code: 'WINTER15',
    title: 'عرض موسمي 15%',
    description: 'خصم موسمي خاص لنهاية العام على المنتجات المختارة.',
    percentOff: 15,
    isSeasonal: true,
    minOrderByCountry: {
      'SD': 18000,
      'SA': 70,
      'EG': 300,
      'QA': 65,
      'JO': 12,
      'OM': 9,
    },
  ),
  Coupon(
    code: 'PORT5',
    title: 'عرض مدينة بورتسودان',
    description: 'خصم خاص 5% لطلبات مدينة بورتسودان.',
    percentOff: 5,
    cityOnly: 'بورتسودان',
  ),
];

const List<OfferBanner> kOffers = [
  OfferBanner(
    id: 'daily-1',
    title: 'خصم اليوم حتى 15%',
    subtitle: 'استخدم الكوبون WINTER15 على السلة',
    badge: 'عرض يومي',
    couponCode: 'WINTER15',
    isDaily: true,
    isSeasonal: true,
  ),
  OfferBanner(
    id: 'free-del-1',
    title: 'توصيل مجاني اليوم',
    subtitle: 'طبّق الكود FREEDEL واستمتع بتوصيل بدون رسوم',
    badge: 'توصيل مجاني',
    couponCode: 'FREEDEL',
    isDaily: true,
  ),
  OfferBanner(
    id: 'city-port',
    title: 'ميزة خاصة لأهل بورتسودان',
    subtitle: 'خصم إضافي 5% عند استخدام PORT5',
    badge: 'عرض المدينة',
    couponCode: 'PORT5',
    cityOnly: 'بورتسودان',
  ),
  OfferBanner(
    id: 'welcome-10',
    title: 'وفّر 10% على كل طلب',
    subtitle: 'استخدم الكود ZOOL10 على جميع المتاجر المشاركة',
    badge: 'خصم عام',
    couponCode: 'ZOOL10',
  ),
];

/// Staging/local sample catalog with independent per-country pricing.
/// No automatic FX conversion is performed between countries.
const List<Shop> kShops = [
  Shop(
    id: 'blue-nile-restaurant',
    name: 'مطعم النيل الأزرق',
    categoryId: 'restaurants',
    rating: 4.9,
    orderCount: 1420,
    deliveryMinutes: 25,
    workingHours: '10:00 ص - 12:00 م',
    image: 'https://picsum.photos/seed/zool-restaurant/800/520',
    description: 'أكلات سودانية أصيلة ومشويات طازجة يومياً.',
    supportedCountries: kAllCountries,
    isFeatured: true,
    isPopular: true,
    hasFreeDelivery: true,
    hasDailyOffer: true,
    discountLabel: 'خصم 15%',
    products: [
      Product(
        id: 'bn-1',
        shopId: 'blue-nile-restaurant',
        name: 'وجبة شية مشوية خاصة',
        description: 'لحم ضأن متبّل مع سلطة دكوة وخبز طازج.',
        pricesByCountry: {'SD': 16000, 'SA': 28, 'EG': 240, 'QA': 26, 'JO': 5.0, 'OM': 2.8},
        compareAtPricesByCountry: {'SD': 19000, 'SA': 34, 'EG': 285, 'QA': 31, 'JO': 6.0, 'OM': 3.3},
        options: [
          ProductOption(label: 'عادي'),
          ProductOption(
            label: 'حجم كبير',
            extraByCountry: {'SD': 5000, 'SA': 9, 'EG': 75, 'QA': 8, 'JO': 1.5, 'OM': 0.9},
          ),
          ProductOption(label: 'بدون شطة'),
        ],
        isBestSeller: true,
        isRecommended: true,
        isDailyOffer: true,
        discountPercent: 15,
        tag: 'الأكثر مبيعاً',
      ),
      Product(
        id: 'bn-2',
        shopId: 'blue-nile-restaurant',
        name: 'صينية ZOOLFAST العائلية',
        description: 'مشويات مشكلة تكفي 4 أشخاص مع مقبلات وعصائر.',
        pricesByCountry: {'SD': 45000, 'SA': 85, 'EG': 720, 'QA': 78, 'JO': 15.0, 'OM': 8.5},
        options: [
          ProductOption(label: 'مع أرز ومقبلات'),
          ProductOption(label: 'مع خبز بلدي فقط'),
        ],
        isRecommended: true,
        tag: 'عرض عائلي',
      ),
      Product(
        id: 'bn-3',
        shopId: 'blue-nile-restaurant',
        name: 'فراخ مشوية على الفحم',
        description: 'دجاجة كاملة مع بطاطس محمرة وثومية.',
        pricesByCountry: {'SD': 19000, 'SA': 34, 'EG': 295, 'QA': 32, 'JO': 6.0, 'OM': 3.4},
        options: [ProductOption(label: 'عادي'), ProductOption(label: 'سبايسي')],
        isBestSeller: true,
      ),
    ],
  ),
  Shop(
    id: 'port-supermarket',
    name: 'سوبرماركت الميناء',
    categoryId: 'supermarket',
    rating: 4.8,
    orderCount: 2150,
    deliveryMinutes: 20,
    workingHours: '08:00 ص - 01:00 ص',
    image: 'https://picsum.photos/seed/zool-market/800/520',
    description: 'كل مستلزمات البيت والمواد الغذائية الأساسية.',
    supportedCountries: kAllCountries,
    isFeatured: true,
    isPopular: true,
    hasFreeDelivery: true,
    discountLabel: 'توصيل مجاني',
    products: [
      Product(
        id: 'pm-1',
        shopId: 'port-supermarket',
        name: 'سلة التموين الأسبوعي',
        description: 'أرز، سكر، دقيق، زيت طعام، وصلصة طماطم.',
        pricesByCountry: {'SD': 38000, 'SA': 69, 'EG': 620, 'QA': 64, 'JO': 12.5, 'OM': 7.0},
        compareAtPricesByCountry: {'SD': 44000, 'SA': 79, 'EG': 710, 'QA': 74, 'JO': 14.5, 'OM': 8.0},
        options: [
          ProductOption(label: 'سلة متوسطة'),
          ProductOption(
            label: 'سلة عائلية كبيرة',
            extraByCountry: {'SD': 18000, 'SA': 32, 'EG': 290, 'QA': 30, 'JO': 6.0, 'OM': 3.3},
          ),
        ],
        isBestSeller: true,
        isDailyOffer: true,
        discountPercent: 12,
        tag: 'الأكثر توفيراً',
      ),
      Product(
        id: 'pm-2',
        shopId: 'port-supermarket',
        name: 'كرتونة مياه معدنية (12 عبوة)',
        description: 'عبوات 1.5 لتر جاهزة للتوصيل.',
        pricesByCountry: {'SD': 9000, 'SA': 14, 'EG': 95, 'QA': 13, 'JO': 2.5, 'OM': 1.4},
        isRecommended: true,
      ),
      Product(
        id: 'pm-3',
        shopId: 'port-supermarket',
        name: 'باقة إفطار الصباح',
        description: 'جبن، حليب، شاي، قهوة، ومخبوزات طازجة.',
        pricesByCountry: {'SD': 15000, 'SA': 27, 'EG': 225, 'QA': 25, 'JO': 4.8, 'OM': 2.6},
      ),
    ],
  ),
  Shop(
    id: 'shifa-pharmacy',
    name: 'صيدلية الشفاء',
    categoryId: 'pharmacy',
    rating: 4.9,
    orderCount: 980,
    deliveryMinutes: 18,
    workingHours: 'مفتوح 24 ساعة',
    image: 'https://picsum.photos/seed/zool-pharmacy/800/520',
    description: 'خدمة صيدلانية سريعة ومستحضرات عناية موثوقة.',
    supportedCountries: kAllCountries,
    isFeatured: true,
    isPopular: true,
    products: [
      Product(
        id: 'sp-1',
        shopId: 'shifa-pharmacy',
        name: 'حقيبة الإسعافات الأولية',
        description: 'ضمادات، مطهر، مسكن، وميزان حرارة رقمي.',
        pricesByCountry: {'SD': 28000, 'SA': 55, 'EG': 480, 'QA': 52, 'JO': 9.5, 'OM': 5.5},
        isBestSeller: true,
        tag: 'ضروري للمنزل',
      ),
      Product(
        id: 'sp-2',
        shopId: 'shifa-pharmacy',
        name: 'فيتامين سي + زنك فوار',
        description: 'لدعم المناعة اليومية (20 قرصاً).',
        pricesByCountry: {'SD': 11500, 'SA': 24, 'EG': 145, 'QA': 22, 'JO': 4.2, 'OM': 2.4},
        isRecommended: true,
      ),
    ],
  ),
  Shop(
    id: 'portsudan-fresh',
    name: 'خيرات السوق الطازجة',
    categoryId: 'produce',
    rating: 4.7,
    orderCount: 740,
    deliveryMinutes: 28,
    workingHours: '07:00 ص - 10:00 م',
    image: 'https://picsum.photos/seed/zool-vegetables/800/520',
    description: 'خضار وفواكه منتقاة يومياً من المزرعة إلى بابك.',
    supportedCountries: kAllCountries,
    hasDailyOffer: true,
    discountLabel: 'خصم 10%',
    products: [
      Product(
        id: 'pf-1',
        shopId: 'portsudan-fresh',
        name: 'بوكس الخضار اليومي (5 كجم)',
        description: 'طماطم، بصل، بطاطس، خيار، وليمون طازج.',
        pricesByCountry: {'SD': 14000, 'SA': 26, 'EG': 160, 'QA': 24, 'JO': 4.5, 'OM': 2.5},
        compareAtPricesByCountry: {'SD': 16000, 'SA': 29, 'EG': 185, 'QA': 27, 'JO': 5.0, 'OM': 2.9},
        isDailyOffer: true,
        discountPercent: 10,
        isBestSeller: true,
        tag: 'قطاف اليوم',
      ),
      Product(
        id: 'pf-2',
        shopId: 'portsudan-fresh',
        name: 'سلة الفواكه الموسمية',
        description: 'موز، مانجو، برتقال، وتفاح منتقى بعناية.',
        pricesByCountry: {'SD': 18500, 'SA': 36, 'EG': 240, 'QA': 34, 'JO': 6.5, 'OM': 3.6},
      ),
    ],
  ),
  Shop(
    id: 'golden-oven-bakery',
    name: 'مخبز وحلويات الفرن الذهبي',
    categoryId: 'bakery',
    rating: 4.8,
    orderCount: 890,
    deliveryMinutes: 22,
    workingHours: '06:30 ص - 11:30 م',
    image: 'https://picsum.photos/seed/zool-bakery/800/520',
    description: 'معجنات طازجة، كيك مناسبات، وحلويات شرقية فاخرة.',
    supportedCountries: kAllCountries,
    isFeatured: true,
    hasFreeDelivery: true,
    products: [
      Product(
        id: 'gb-1',
        shopId: 'golden-oven-bakery',
        name: 'بوكس كرواسون ومعجنات مشكلة',
        description: '12 قطعة مخبوزة طازجة بالزبدة والجبن والزعتر.',
        pricesByCountry: {'SD': 15000, 'SA': 32, 'EG': 220, 'QA': 30, 'JO': 5.5, 'OM': 3.1},
        options: [
          ProductOption(label: 'مشكل'),
          ProductOption(label: 'بالشوكولاتة'),
          ProductOption(label: 'مالح'),
        ],
        isRecommended: true,
        isBestSeller: true,
        tag: 'مخبوز الآن',
      ),
      Product(
        id: 'gb-2',
        shopId: 'golden-oven-bakery',
        name: 'صينية بقلاوة فستق فاخرة',
        description: 'وزن 1 كجم محضّرة بالسمن البلدي والفستق.',
        pricesByCountry: {'SD': 32000, 'SA': 68, 'EG': 460, 'QA': 64, 'JO': 12.0, 'OM': 6.8},
      ),
    ],
  ),
  Shop(
    id: 'zool-style-clothing',
    name: 'دار الأناقة للملابس',
    categoryId: 'clothing',
    rating: 4.6,
    orderCount: 410,
    deliveryMinutes: 40,
    workingHours: '10:00 ص - 11:00 م',
    image: 'https://picsum.photos/seed/zool-clothing/800/520',
    description: 'ملابس قطنية يومية وأزياء شبابية وأطفال بجودة عالية.',
    supportedCountries: kAllCountries,
    hasDailyOffer: true,
    discountLabel: 'خصم 20%',
    products: [
      Product(
        id: 'zc-1',
        shopId: 'zool-style-clothing',
        name: 'قميص قطني كاجوال فاخر',
        description: 'خامة قطن 100% مريحة ومناسبة للأجواء الحارة.',
        pricesByCountry: {'SD': 29000, 'SA': 65, 'EG': 520, 'QA': 60, 'JO': 11.5, 'OM': 6.5},
        compareAtPricesByCountry: {'SD': 36000, 'SA': 82, 'EG': 650, 'QA': 75, 'JO': 14.5, 'OM': 8.2},
        options: [
          ProductOption(label: 'مقاس M'),
          ProductOption(label: 'مقاس L'),
          ProductOption(label: 'مقاس XL'),
        ],
        isDailyOffer: true,
        discountPercent: 20,
        isRecommended: true,
      ),
      Product(
        id: 'zc-2',
        shopId: 'zool-style-clothing',
        name: 'طقم رياضي مريح قطعتين',
        description: 'تصميم عصري مناسب للمشي والرياضة اليومية.',
        pricesByCountry: {'SD': 42000, 'SA': 95, 'EG': 780, 'QA': 89, 'JO': 17.0, 'OM': 9.5},
        options: [
          ProductOption(label: 'أسود — M'),
          ProductOption(label: 'أسود — L'),
          ProductOption(label: 'رمادي — L'),
        ],
      ),
    ],
  ),
  Shop(
    id: 'fast-tech-electronics',
    name: 'فاست تك للإلكترونيات',
    categoryId: 'electronics',
    rating: 4.8,
    orderCount: 620,
    deliveryMinutes: 35,
    workingHours: '09:30 ص - 11:00 م',
    image: 'https://picsum.photos/seed/zool-electronics/800/520',
    description: 'سماعات، شواحن أصلية، وإكسسوارات الهواتف الذكية.',
    supportedCountries: kAllCountries,
    isPopular: true,
    hasFreeDelivery: true,
    products: [
      Product(
        id: 'ft-1',
        shopId: 'fast-tech-electronics',
        name: 'شاحن سريع 65W أصلي + كابل',
        description: 'يدعم الشحن السريع للهواتف والأجهزة اللوحية.',
        pricesByCountry: {'SD': 35000, 'SA': 79, 'EG': 690, 'QA': 75, 'JO': 14.0, 'OM': 7.9},
        options: [
          ProductOption(label: 'منفذ Type-C'),
          ProductOption(label: 'منفذ Lightning'),
        ],
        isBestSeller: true,
        isRecommended: true,
        tag: 'ضمان 6 أشهر',
      ),
      Product(
        id: 'ft-2',
        shopId: 'fast-tech-electronics',
        name: 'سماعة بلوتوث لاسلكية بعزل ضوضاء',
        description: 'بطارية تدوم حتى 24 ساعة مع علبة شحن سريعة.',
        pricesByCountry: {'SD': 58000, 'SA': 129, 'EG': 1150, 'QA': 119, 'JO': 23.0, 'OM': 12.9},
        options: [
          ProductOption(label: 'لون أسود'),
          ProductOption(label: 'لون أبيض'),
        ],
      ),
    ],
  ),
  Shop(
    id: 'zool-variety-store',
    name: 'متجر زول المتنوع',
    categoryId: 'general',
    rating: 4.7,
    orderCount: 530,
    deliveryMinutes: 30,
    workingHours: '09:00 ص - 10:30 م',
    image: 'https://picsum.photos/seed/zool-variety/800/520',
    description: 'أدوات منزلية، هدايا، ومستلزمات مدرسية ومكتبية.',
    supportedCountries: kAllCountries,
    hasDailyOffer: true,
    products: [
      Product(
        id: 'zv-1',
        shopId: 'zool-variety-store',
        name: 'حافظة حرارية للماء والقهوة (1 لتر)',
        description: 'تحفظ الحرارة والبرودة حتى 12 ساعة.',
        pricesByCountry: {'SD': 22000, 'SA': 45, 'EG': 360, 'QA': 42, 'JO': 8.0, 'OM': 4.5},
        options: [
          ProductOption(label: 'أصفر'),
          ProductOption(label: 'أسود'),
        ],
        isRecommended: true,
      ),
      Product(
        id: 'zv-2',
        shopId: 'zool-variety-store',
        name: 'طقم منظمات منزلية (4 قطع)',
        description: 'عملي لترتيب المطبخ والغرف بأناقة.',
        pricesByCountry: {'SD': 26000, 'SA': 54, 'EG': 420, 'QA': 49, 'JO': 9.5, 'OM': 5.4},
      ),
    ],
  ),
];

List<PaymentMethod> paymentMethodsForCountry(Country country) {
  return kPaymentMethods
      .where((m) => m.countries.contains(country.code))
      .toList();
}

CategoryItem categoryById(String id) {
  return kCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kCategories.first,
  );
}

List<Product> allProductsForCountry(String countryCode) {
  final list = <Product>[];
  for (final shop in kShops) {
    if (!shop.servesCountry(countryCode)) continue;
    for (final product in shop.products) {
      if (product.priceForCountry(countryCode) != null) {
        list.add(product);
      }
    }
  }
  return list;
}

Shop? shopById(String id) {
  for (final shop in kShops) {
    if (shop.id == id) return shop;
  }
  return null;
}

Coupon? couponByCode(String rawCode) {
  final code = rawCode.trim().toUpperCase();
  for (final coupon in kCoupons) {
    if (coupon.code.toUpperCase() == code) return coupon;
  }
  return null;
}
