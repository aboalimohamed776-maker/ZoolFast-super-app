import 'package:flutter/material.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.city,
    required this.currency,
    required this.symbol,
    required this.flag,
    required this.rateFromUsd,
    required this.roundTo,
    required this.hasLocalActivation,
  });

  final String code;
  final String name;
  final String city;
  final String currency;
  final String symbol;
  final String flag;

  /// Exchange multiplier applied to base USD prices.
  final double rateFromUsd;

  /// Rounding step for clean, natural local price display (e.g. 100 SDG or 1 SAR).
  final double roundTo;

  /// Sudan uses weekly local activation via Bankak / Fawry / Ocash.
  final bool hasLocalActivation;

  double convertFromUsd(double usdPrice) {
    final raw = usdPrice * rateFromUsd;
    if (roundTo <= 1) {
      return raw.roundToDouble();
    }
    return (raw / roundTo).round() * roundTo;
  }

  String formatAmount(double amount) {
    final intValue = amount.round();
    final digits = intValue.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()} $symbol';
  }
}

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

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.baseUsdPrice,
    this.tag,
  });

  final String id;
  final String name;
  final String description;
  final double baseUsdPrice;
  final String? tag;
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.rating,
    required this.deliveryMinutes,
    required this.image,
    required this.description,
    required this.products,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String categoryId;
  final double rating;
  final int deliveryMinutes;
  final String image;
  final String description;
  final List<Product> products;
  final bool isFeatured;
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.sudanOnly,
    this.accountHint,
  });

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final bool sudanOnly;
  final String? accountHint;
}

class CartLine {
  CartLine({
    required this.shopId,
    required this.shopName,
    required this.productId,
    required this.productName,
    required this.baseUsdPrice,
    required this.quantity,
  });

  final String shopId;
  final String shopName;
  final String productId;
  final String productName;
  final double baseUsdPrice;
  int quantity;

  double lineTotalLocal(Country country) =>
      country.convertFromUsd(baseUsdPrice) * quantity;

  Map<String, dynamic> toJson() => {
        'shopId': shopId,
        'shopName': shopName,
        'productId': productId,
        'productName': productName,
        'baseUsdPrice': baseUsdPrice,
        'quantity': quantity,
      };

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
        shopId: json['shopId'] as String? ?? '',
        shopName: json['shopName'] as String? ?? '',
        productId: json['productId'] as String? ?? '',
        productName: json['productName'] as String? ?? '',
        baseUsdPrice: (json['baseUsdPrice'] as num?)?.toDouble() ?? 0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

enum OrderStatus {
  received('تم استلام الطلب', Color(0xFF1D4ED8)),
  preparing('جاري التجهيز', Color(0xFFD97706)),
  onTheWay('في الطريق إليك', Color(0xFF7C3AED)),
  delivered('تم التوصيل', Color(0xFF15803D));

  const OrderStatus(this.label, this.color);
  final String label;
  final Color color;

  OrderStatus get next {
    final idx = OrderStatus.values.indexOf(this);
    if (idx >= OrderStatus.values.length - 1) return this;
    return OrderStatus.values[idx + 1];
  }
}

class OrderRecord {
  OrderRecord({
    required this.id,
    required this.createdAt,
    required this.countryCode,
    required this.currencySymbol,
    required this.subtotalLocal,
    required this.serviceFeeLocal,
    required this.totalLocal,
    required this.paymentMethodLabel,
    required this.deliveryAddress,
    required this.status,
    required this.items,
  });

  final String id;
  final DateTime createdAt;
  final String countryCode;
  final String currencySymbol;
  final double subtotalLocal;
  final double serviceFeeLocal;
  final double totalLocal;
  final String paymentMethodLabel;
  final String deliveryAddress;
  OrderStatus status;
  final List<CartLine> items;

  int get totalUnits => items.fold(0, (sum, line) => sum + line.quantity);

  String get summaryText => items
      .map((line) => '${line.productName} ×${line.quantity}')
      .join(' · ');

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'countryCode': countryCode,
        'currencySymbol': currencySymbol,
        'subtotalLocal': subtotalLocal,
        'serviceFeeLocal': serviceFeeLocal,
        'totalLocal': totalLocal,
        'paymentMethodLabel': paymentMethodLabel,
        'deliveryAddress': deliveryAddress,
        'status': status.name,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String? ?? OrderStatus.received.name;
    final status = OrderStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => OrderStatus.received,
    );
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return OrderRecord(
      id: json['id'] as String? ?? 'ZF-0000',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      countryCode: json['countryCode'] as String? ?? 'SD',
      currencySymbol: json['currencySymbol'] as String? ?? 'جنيه',
      subtotalLocal: (json['subtotalLocal'] as num?)?.toDouble() ?? 0,
      serviceFeeLocal: (json['serviceFeeLocal'] as num?)?.toDouble() ?? 0,
      totalLocal: (json['totalLocal'] as num?)?.toDouble() ?? 0,
      paymentMethodLabel: json['paymentMethodLabel'] as String? ?? 'بنكك',
      deliveryAddress: json['deliveryAddress'] as String? ?? '',
      status: status,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartLine.fromJson)
          .toList(),
    );
  }
}
