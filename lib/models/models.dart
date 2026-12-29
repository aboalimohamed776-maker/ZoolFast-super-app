import 'package:flutter/material.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class ProductOption {
  const ProductOption({
    required this.label,
    this.extraByCountry = const {},
  });

  final String label;
  final Map<String, double> extraByCountry;

  double extraForCountry(String countryCode) => extraByCountry[countryCode] ?? 0;
}

class Product {
  const Product({
    required this.id,
    required this.shopId,
    required this.name,
    required this.description,
    required this.pricesByCountry,
    this.compareAtPricesByCountry = const {},
    this.options = const [],
    this.isAvailable = true,
    this.isBestSeller = false,
    this.isRecommended = false,
    this.isDailyOffer = false,
    this.discountPercent = 0,
    this.image,
    this.tag,
  });

  final String id;
  final String shopId;
  final String name;
  final String description;

  /// Independent local prices per country code (SDG, SAR, EGP, QAR, JOD, OMR).
  final Map<String, double> pricesByCountry;
  final Map<String, double> compareAtPricesByCountry;
  final List<ProductOption> options;
  final bool isAvailable;
  final bool isBestSeller;
  final bool isRecommended;
  final bool isDailyOffer;
  final int discountPercent;
  final String? image;
  final String? tag;

  double? priceForCountry(String countryCode) => pricesByCountry[countryCode];

  double? compareAtForCountry(String countryCode) =>
      compareAtPricesByCountry[countryCode];
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.rating,
    required this.orderCount,
    required this.deliveryMinutes,
    required this.workingHours,
    required this.image,
    required this.description,
    required this.supportedCountries,
    required this.products,
    this.isOpen = true,
    this.isFeatured = false,
    this.isPopular = false,
    this.hasFreeDelivery = false,
    this.hasDailyOffer = false,
    this.discountLabel,
    this.cityOverrides = const {},
  });

  final String id;
  final String name;
  final String categoryId;
  final double rating;
  final int orderCount;
  final int deliveryMinutes;
  final String workingHours;
  final String image;
  final String description;
  final List<String> supportedCountries;
  final List<Product> products;
  final bool isOpen;
  final bool isFeatured;
  final bool isPopular;
  final bool hasFreeDelivery;
  final bool hasDailyOffer;
  final String? discountLabel;

  /// Optional list of highlighted cities per country; empty means country-wide coverage.
  final Map<String, List<String>> cityOverrides;

  bool servesCountry(String countryCode) =>
      supportedCountries.contains(countryCode);

  String cityLabel(String countryCode, String selectedCity) {
    final cities = cityOverrides[countryCode];
    if (cities != null && cities.contains(selectedCity)) {
      return selectedCity;
    }
    return selectedCity;
  }
}

class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.description,
    this.percentOff = 0,
    this.freeDelivery = false,
    this.minOrderByCountry = const {},
    this.cityOnly,
    this.isSeasonal = false,
    this.expiresLabel = '31 ديسمبر 2026',
  });

  final String code;
  final String title;
  final String description;
  final int percentOff;
  final bool freeDelivery;
  final Map<String, double> minOrderByCountry;
  final String? cityOnly;
  final bool isSeasonal;
  final String expiresLabel;

  double minOrderFor(String countryCode) =>
      minOrderByCountry[countryCode] ?? 0;
}

class OfferBanner {
  const OfferBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.couponCode,
    this.categoryId,
    this.cityOnly,
    this.isSeasonal = false,
    this.isDaily = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final String couponCode;
  final String? categoryId;
  final String? cityOnly;
  final bool isSeasonal;
  final bool isDaily;
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.statusLabel,
    required this.icon,
    required this.countries,
    required this.requiresVerification,
    required this.isAvailable,
    this.accountHint,
  });

  final String id;
  final String label;
  final String subtitle;
  final String statusLabel;
  final IconData icon;
  final List<String> countries;
  final bool requiresVerification;
  final bool isAvailable;
  final String? accountHint;
}

enum TransactionStatus {
  pendingVerification('بانتظار التحقق', Color(0xFFD97706)),
  cashOnDeliveryDue('يُدفع عند الاستلام', Color(0xFF1D4ED8)),
  verified('تم التحقق', Color(0xFF15803D)),
  failed('فشلت العملية', Color(0xFFD62828));

  const TransactionStatus(this.label, this.color);
  final String label;
  final Color color;
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.orderId,
    required this.methodId,
    required this.methodLabel,
    required this.amount,
    required this.currencyCode,
    required this.currencySymbol,
    required this.status,
    required this.createdAt,
    this.referenceNumber = '',
  });

  final String id;
  final String orderId;
  final String methodId;
  final String methodLabel;
  final double amount;
  final String currencyCode;
  final String currencySymbol;
  final TransactionStatus status;
  final DateTime createdAt;
  final String referenceNumber;

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'methodId': methodId,
        'methodLabel': methodLabel,
        'amount': amount,
        'currencyCode': currencyCode,
        'currencySymbol': currencySymbol,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'referenceNumber': referenceNumber,
      };

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        json['status'] as String? ?? TransactionStatus.pendingVerification.name;
    final status = TransactionStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => TransactionStatus.pendingVerification,
    );
    return TransactionRecord(
      id: json['id'] as String? ?? 'TX-0000',
      orderId: json['orderId'] as String? ?? '',
      methodId: json['methodId'] as String? ?? '',
      methodLabel: json['methodLabel'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currencyCode'] as String? ?? 'SDG',
      currencySymbol: json['currencySymbol'] as String? ?? 'ج.س',
      status: status,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      referenceNumber: json['referenceNumber'] as String? ?? '',
    );
  }
}

class CartLine {
  CartLine({
    required this.shopId,
    required this.shopName,
    required this.productId,
    required this.productName,
    required this.unitPriceLocal,
    required this.quantity,
    this.selectedOption = '',
    this.currencyCode = 'SDG',
  });

  final String shopId;
  final String shopName;
  final String productId;
  final String productName;
  final double unitPriceLocal;
  int quantity;
  final String selectedOption;
  final String currencyCode;

  String get lineKey =>
      selectedOption.isEmpty ? productId : '$productId::$selectedOption';

  double get lineTotalLocal => unitPriceLocal * quantity;

  Map<String, dynamic> toJson() => {
        'shopId': shopId,
        'shopName': shopName,
        'productId': productId,
        'productName': productName,
        'unitPriceLocal': unitPriceLocal,
        'quantity': quantity,
        'selectedOption': selectedOption,
        'currencyCode': currencyCode,
      };

  factory CartLine.fromJson(Map<String, dynamic> json) {
    // Support backward-compatible migration from v0.6.0 CartLine JSON.
    final legacyUsd = (json['baseUsdPrice'] as num?)?.toDouble();
    final price = (json['unitPriceLocal'] as num?)?.toDouble() ??
        (legacyUsd != null ? (legacyUsd * 2600).roundToDouble() : 0);
    return CartLine(
      shopId: json['shopId'] as String? ?? '',
      shopName: json['shopName'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      unitPriceLocal: price,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      selectedOption: json['selectedOption'] as String? ?? '',
      currencyCode: json['currencyCode'] as String? ?? 'SDG',
    );
  }
}

/// Seven official order lifecycle statuses.
enum OrderStatus {
  pendingConfirmation('بانتظار التأكيد', Color(0xFFD97706)),
  accepted('تم قبول الطلب', Color(0xFF1D4ED8)),
  preparing('قيد التجهيز', Color(0xFF2563EB)),
  readyForDelivery('جاهز للتوصيل', Color(0xFF0F766E)),
  outForDelivery('قيد التوصيل', Color(0xFF7C3AED)),
  delivered('تم التسليم', Color(0xFF15803D)),
  cancelled('ملغي', Color(0xFFD62828));

  const OrderStatus(this.label, this.color);
  final String label;
  final Color color;

  bool get canCancel =>
      this == OrderStatus.pendingConfirmation || this == OrderStatus.accepted;
}

class OrderRecord {
  OrderRecord({
    required this.id,
    required this.accountId,
    required this.createdAt,
    required this.countryCode,
    required this.cityName,
    required this.currencySymbol,
    required this.subtotalLocal,
    required this.deliveryFeeLocal,
    required this.discountLocal,
    required this.totalLocal,
    required this.paymentMethodId,
    required this.paymentMethodLabel,
    required this.paymentStatus,
    required this.deliveryAddress,
    required this.status,
    required this.items,
    this.couponCode = '',
    this.transactionId = '',
    this.paymentReference = '',
  });

  final String id;
  final String accountId;
  final DateTime createdAt;
  final String countryCode;
  final String cityName;
  final String currencySymbol;
  final double subtotalLocal;
  final double deliveryFeeLocal;
  final double discountLocal;
  final double totalLocal;
  final String paymentMethodId;
  final String paymentMethodLabel;
  TransactionStatus paymentStatus;
  final String deliveryAddress;
  OrderStatus status;
  final List<CartLine> items;
  final String couponCode;
  final String transactionId;
  final String paymentReference;

  int get totalUnits => items.fold(0, (sum, line) => sum + line.quantity);

  String get summaryText => items
      .map((line) => line.selectedOption.isEmpty
          ? '${line.productName} ×${line.quantity}'
          : '${line.productName} (${line.selectedOption}) ×${line.quantity}')
      .join(' · ');

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'createdAt': createdAt.toIso8601String(),
        'countryCode': countryCode,
        'cityName': cityName,
        'currencySymbol': currencySymbol,
        'subtotalLocal': subtotalLocal,
        'deliveryFeeLocal': deliveryFeeLocal,
        'discountLocal': discountLocal,
        'totalLocal': totalLocal,
        'paymentMethodId': paymentMethodId,
        'paymentMethodLabel': paymentMethodLabel,
        'paymentStatus': paymentStatus.name,
        'deliveryAddress': deliveryAddress,
        'status': status.name,
        'items': items.map((e) => e.toJson()).toList(),
        'couponCode': couponCode,
        'transactionId': transactionId,
        'paymentReference': paymentReference,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        json['status'] as String? ?? OrderStatus.pendingConfirmation.name;
    // Map legacy v0.6 status names cleanly.
    final normalizedStatus = rawStatus == 'received'
        ? OrderStatus.pendingConfirmation.name
        : rawStatus == 'onTheWay'
            ? OrderStatus.outForDelivery.name
            : rawStatus;
    final status = OrderStatus.values.firstWhere(
      (s) => s.name == normalizedStatus,
      orElse: () => OrderStatus.pendingConfirmation,
    );
    final rawPayStatus = json['paymentStatus'] as String? ??
        TransactionStatus.pendingVerification.name;
    final payStatus = TransactionStatus.values.firstWhere(
      (s) => s.name == rawPayStatus,
      orElse: () => TransactionStatus.pendingVerification,
    );
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return OrderRecord(
      id: json['id'] as String? ?? 'ZF-0000',
      accountId: json['accountId'] as String? ?? 'guest',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      countryCode: json['countryCode'] as String? ?? 'SD',
      cityName: json['cityName'] as String? ?? '',
      currencySymbol: json['currencySymbol'] as String? ?? 'ج.س',
      subtotalLocal: (json['subtotalLocal'] as num?)?.toDouble() ?? 0,
      deliveryFeeLocal: (json['deliveryFeeLocal'] as num?)?.toDouble() ?? 0,
      discountLocal: (json['discountLocal'] as num?)?.toDouble() ?? 0,
      totalLocal: (json['totalLocal'] as num?)?.toDouble() ?? 0,
      paymentMethodId: json['paymentMethodId'] as String? ?? 'bankak',
      paymentMethodLabel: json['paymentMethodLabel'] as String? ?? 'بنكك',
      paymentStatus: payStatus,
      deliveryAddress: json['deliveryAddress'] as String? ?? '',
      status: status,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartLine.fromJson)
          .toList(),
      couponCode: json['couponCode'] as String? ?? '',
      transactionId: json['transactionId'] as String? ?? '',
      paymentReference: json['paymentReference'] as String? ?? '',
    );
  }
}

enum AuthProviderType {
  email('البريد الإلكتروني'),
  phone('رقم الهاتف'),
  google('Google');

  const AuthProviderType(this.label);
  final String label;
}

class ConsentRecord {
  const ConsentRecord({
    required this.accountId,
    required this.termsVersion,
    required this.acceptedAt,
  });

  final String accountId;
  final String termsVersion;
  final DateTime acceptedAt;

  String get acceptedDate =>
      '${acceptedAt.year}-${acceptedAt.month.toString().padLeft(2, '0')}-${acceptedAt.day.toString().padLeft(2, '0')}';

  String get acceptedTime =>
      '${acceptedAt.hour.toString().padLeft(2, '0')}:${acceptedAt.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'termsVersion': termsVersion,
        'acceptedAt': acceptedAt.toIso8601String(),
      };

  factory ConsentRecord.fromJson(Map<String, dynamic> json) => ConsentRecord(
        accountId: json['accountId'] as String? ?? '',
        termsVersion: json['termsVersion'] as String? ?? '',
        acceptedAt: DateTime.tryParse(json['acceptedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class UserAccount {
  UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.countryCode,
    required this.cityName,
    required this.passwordHash,
    required this.salt,
    required this.providers,
    required this.createdAt,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.termsVersionAccepted = '',
  });

  final String id;
  String fullName;
  String email;
  String phone;
  String countryCode;
  String cityName;
  String passwordHash;
  String salt;
  final List<AuthProviderType> providers;
  final DateTime createdAt;
  bool emailVerified;
  bool phoneVerified;
  String termsVersionAccepted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'countryCode': countryCode,
        'cityName': cityName,
        'passwordHash': passwordHash,
        'salt': salt,
        'providers': providers.map((e) => e.name).toList(),
        'createdAt': createdAt.toIso8601String(),
        'emailVerified': emailVerified,
        'phoneVerified': phoneVerified,
        'termsVersionAccepted': termsVersionAccepted,
      };

  /// Export-safe JSON copy omitting password hash and salt.
  Map<String, dynamic> toSafeJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'countryCode': countryCode,
        'cityName': cityName,
        'providers': providers.map((e) => e.name).toList(),
        'createdAt': createdAt.toIso8601String(),
        'emailVerified': emailVerified,
        'phoneVerified': phoneVerified,
        'termsVersionAccepted': termsVersionAccepted,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final rawProviders = (json['providers'] as List<dynamic>?) ?? const [];
    return UserAccount(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? 'SD',
      cityName: json['cityName'] as String? ?? 'بورتسودان',
      passwordHash: json['passwordHash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      providers: rawProviders
          .map(
            (name) => AuthProviderType.values.firstWhere(
              (p) => p.name == name,
              orElse: () => AuthProviderType.email,
            ),
          )
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      emailVerified: json['emailVerified'] as bool? ?? false,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      termsVersionAccepted: json['termsVersionAccepted'] as String? ?? '',
    );
  }
}

enum OtpChannel { email, phone }

class OtpChallenge {
  OtpChallenge({
    required this.target,
    required this.channel,
    required this.code,
    required this.createdAt,
    required this.expiresAt,
    required this.resendAllowedAt,
    this.consumed = false,
    this.attempts = 0,
  });

  final String target;
  final OtpChannel channel;
  final String code;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime resendAllowedAt;
  bool consumed;
  int attempts;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
  bool canResendAt(DateTime now) => !now.isBefore(resendAllowedAt);
}

enum NotificationType {
  auth('الحساب والتحقق', Icons.verified_user_rounded, Color(0xFF1D4ED8)),
  order('الطلبات', Icons.receipt_long_rounded, Color(0xFF0F766E)),
  status('حالة الطلب', Icons.local_shipping_rounded, Color(0xFF7C3AED)),
  offer('العروض', Icons.local_offer_rounded, Color(0xFFEA580C)),
  discount('الخصومات', Icons.discount_rounded, Color(0xFFD62828)),
  update('التحديثات', Icons.system_update_rounded, Color(0xFF15803D));

  const NotificationType(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.accountId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String accountId;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  bool isRead;

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'type': type.name,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? NotificationType.order.name;
    final type = NotificationType.values.firstWhere(
      (t) => t.name == rawType,
      orElse: () => NotificationType.order,
    );
    return AppNotification(
      id: json['id'] as String? ?? '',
      accountId: json['accountId'] as String? ?? 'all',
      type: type,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.accountId,
    required this.subject,
    required this.message,
    required this.createdAt,
    this.orderId = '',
  });

  final String id;
  final String accountId;
  final String subject;
  final String message;
  final DateTime createdAt;
  final String orderId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'subject': subject,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'orderId': orderId,
      };

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: json['id'] as String? ?? '',
        accountId: json['accountId'] as String? ?? 'guest',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        orderId: json['orderId'] as String? ?? '',
      );
}

class CityRequest {
  const CityRequest({
    required this.countryCode,
    required this.cityName,
    required this.regionName,
    required this.createdAt,
  });

  final String countryCode;
  final String cityName;
  final String regionName;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'countryCode': countryCode,
        'cityName': cityName,
        'regionName': regionName,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CityRequest.fromJson(Map<String, dynamic> json) => CityRequest(
        countryCode: json['countryCode'] as String? ?? 'SD',
        cityName: json['cityName'] as String? ?? '',
        regionName: json['regionName'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
