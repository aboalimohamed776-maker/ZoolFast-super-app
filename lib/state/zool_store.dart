import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/mock_data.dart';
import '../models/models.dart';

class ZoolStore extends ChangeNotifier {
  static const _kCountryKey = 'zoolfast_country_code';
  static const _kAddressKey = 'zoolfast_delivery_address';
  static const _kCartKey = 'zoolfast_cart';
  static const _kOrdersKey = 'zoolfast_orders';
  static const _kPaymentKey = 'zoolfast_payment_id';

  Country _country = kCountries.first;
  String _deliveryAddress = '';
  String _paymentMethodId = 'bankak';
  String _searchQuery = '';
  final List<CartLine> _cart = [];
  final List<OrderRecord> _orders = [];
  bool _hydrated = false;
  Future<void> _lastPersist = Future.value();

  Country get country => _country;
  String get deliveryAddress => _deliveryAddress;
  String get searchQuery => _searchQuery;
  List<CartLine> get cart => List.unmodifiable(_cart);
  List<OrderRecord> get orders => List.unmodifiable(_orders);
  bool get isHydrated => _hydrated;

  Future<void> flushPersistence() => _lastPersist;

  PaymentMethod get selectedPaymentMethod {
    final available = paymentMethodsForCountry(_country);
    return available.firstWhere(
      (m) => m.id == _paymentMethodId,
      orElse: () => available.first,
    );
  }

  int get cartItemCount =>
      _cart.fold(0, (sum, line) => sum + line.quantity);

  int quantityOf(String productId) {
    for (final line in _cart) {
      if (line.productId == productId) return line.quantity;
    }
    return 0;
  }

  double get subtotalLocal =>
      _cart.fold(0, (sum, line) => sum + line.lineTotalLocal(_country));

  double get serviceFeeLocal {
    if (_cart.isEmpty || _country.hasLocalActivation) return 0;
    final raw = subtotalLocal * kInternationalCommissionRate;
    if (_country.roundTo <= 1) return raw.roundToDouble();
    return (raw / _country.roundTo).round() * _country.roundTo;
  }

  double get totalLocal => subtotalLocal + serviceFeeLocal;

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCountry = prefs.getString(_kCountryKey);
      if (savedCountry != null) {
        _country = countryByCode(savedCountry);
      }
      _deliveryAddress = prefs.getString(_kAddressKey) ?? '';
      final savedPayment = prefs.getString(_kPaymentKey);
      if (savedPayment != null) {
        _paymentMethodId = savedPayment;
      } else {
        _paymentMethodId = paymentMethodsForCountry(_country).first.id;
      }

      final rawCart = prefs.getString(_kCartKey);
      if (rawCart != null && rawCart.isNotEmpty) {
        final decoded = jsonDecode(rawCart) as List<dynamic>;
        _cart
          ..clear()
          ..addAll(decoded
              .whereType<Map<String, dynamic>>()
              .map(CartLine.fromJson)
              .where((line) => line.quantity > 0));
      }

      final rawOrders = prefs.getString(_kOrdersKey);
      if (rawOrders != null && rawOrders.isNotEmpty) {
        final decoded = jsonDecode(rawOrders) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(decoded
              .whereType<Map<String, dynamic>>()
              .map(OrderRecord.fromJson));
      }
    } catch (_) {
      // Fall back gracefully to in-memory defaults if storage is unavailable.
    } finally {
      _hydrated = true;
      notifyListeners();
    }
  }

  void _persist() {
    final countryCode = _country.code;
    final address = _deliveryAddress;
    final paymentId = _paymentMethodId;
    final cartJson = jsonEncode(_cart.map((e) => e.toJson()).toList());
    final ordersJson = jsonEncode(_orders.map((e) => e.toJson()).toList());

    _lastPersist = _lastPersist.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kCountryKey, countryCode);
        await prefs.setString(_kAddressKey, address);
        await prefs.setString(_kPaymentKey, paymentId);
        await prefs.setString(_kCartKey, cartJson);
        await prefs.setString(_kOrdersKey, ordersJson);
      } catch (_) {
        // Ignore persistence errors in restricted test environments.
      }
    });
  }

  void selectCountry(Country value) {
    _country = value;
    final available = paymentMethodsForCountry(value);
    if (!available.any((m) => m.id == _paymentMethodId)) {
      _paymentMethodId = available.first.id;
    }
    notifyListeners();
    _persist();
  }

  void selectPaymentMethod(String methodId) {
    _paymentMethodId = methodId;
    notifyListeners();
    _persist();
  }

  void updateDeliveryAddress(String value) {
    _deliveryAddress = value.trim();
    notifyListeners();
    _persist();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addProduct(Shop shop, Product product) {
    final existingIndex =
        _cart.indexWhere((line) => line.productId == product.id);
    if (existingIndex >= 0) {
      _cart[existingIndex].quantity += 1;
    } else {
      _cart.add(
        CartLine(
          shopId: shop.id,
          shopName: shop.name,
          productId: product.id,
          productName: product.name,
          baseUsdPrice: product.baseUsdPrice,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
    _persist();
  }

  void incrementQuantity(CartLine line) {
    line.quantity += 1;
    notifyListeners();
    _persist();
  }

  void decrementQuantity(CartLine line) {
    if (line.quantity <= 1) {
      _cart.remove(line);
    } else {
      line.quantity -= 1;
    }
    notifyListeners();
    _persist();
  }

  void decrementProductById(String productId) {
    final index = _cart.indexWhere((line) => line.productId == productId);
    if (index < 0) return;
    decrementQuantity(_cart[index]);
  }

  void removeLine(CartLine line) {
    _cart.remove(line);
    notifyListeners();
    _persist();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
    _persist();
  }

  OrderRecord? checkout({String? addressOverride, String? referenceNote}) {
    if (_cart.isEmpty) return null;
    final now = DateTime.now();
    final address = (addressOverride?.trim().isNotEmpty ?? false)
        ? addressOverride!.trim()
        : (_deliveryAddress.isNotEmpty
            ? _deliveryAddress
            : '${_country.city} - توصيل سريع');
    final id = 'ZF-${now.millisecondsSinceEpoch.toString().substring(8)}';
    final method = selectedPaymentMethod;
    final paymentLabel = (referenceNote != null && referenceNote.trim().isNotEmpty)
        ? '${method.label} (${referenceNote.trim()})'
        : method.label;

    final record = OrderRecord(
      id: id,
      createdAt: now,
      countryCode: _country.code,
      currencySymbol: _country.symbol,
      subtotalLocal: subtotalLocal,
      serviceFeeLocal: serviceFeeLocal,
      totalLocal: totalLocal,
      paymentMethodLabel: paymentLabel,
      deliveryAddress: address,
      status: OrderStatus.received,
      items: _cart
          .map(
            (l) => CartLine(
              shopId: l.shopId,
              shopName: l.shopName,
              productId: l.productId,
              productName: l.productName,
              baseUsdPrice: l.baseUsdPrice,
              quantity: l.quantity,
            ),
          )
          .toList(),
    );

    if (addressOverride != null && addressOverride.trim().isNotEmpty) {
      _deliveryAddress = addressOverride.trim();
    }
    _orders.insert(0, record);
    _cart.clear();
    notifyListeners();
    _persist();
    return record;
  }

  void advanceOrderStatus(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) return;
    _orders[index].status = _orders[index].status.next;
    notifyListeners();
    _persist();
  }

  void reorder(OrderRecord order) {
    for (final item in order.items) {
      final existingIndex =
          _cart.indexWhere((line) => line.productId == item.productId);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += item.quantity;
      } else {
        _cart.add(
          CartLine(
            shopId: item.shopId,
            shopName: item.shopName,
            productId: item.productId,
            productName: item.productName,
            baseUsdPrice: item.baseUsdPrice,
            quantity: item.quantity,
          ),
        );
      }
    }
    notifyListeners();
    _persist();
  }

  void clearOrders() {
    _orders.clear();
    notifyListeners();
    _persist();
  }

  List<Shop> searchShops(String query, {String? categoryId}) {
    final q = query.trim().toLowerCase();
    return kShops.where((shop) {
      if (categoryId != null && shop.categoryId != categoryId) return false;
      if (q.isEmpty) return true;
      if (shop.name.toLowerCase().contains(q) ||
          shop.description.toLowerCase().contains(q)) {
        return true;
      }
      return shop.products.any(
        (p) =>
            p.name.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q),
      );
    }).toList();
  }
}
