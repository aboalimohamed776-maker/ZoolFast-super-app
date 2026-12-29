import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../data/geography_data.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/auth_service.dart';

class ActionResult {
  const ActionResult.ok([this.message = '']) : success = true;
  const ActionResult.error(this.message) : success = false;

  final bool success;
  final String message;
}

class ZoolStore extends ChangeNotifier {
  // v0.6.0 legacy-compatible keys (preserved so user data is never wiped).
  static const _kCountryKey = 'zoolfast_country_code';
  static const _kAddressKey = 'zoolfast_delivery_address';
  static const _kCartKey = 'zoolfast_cart';
  static const _kOrdersKey = 'zoolfast_orders';
  static const _kPaymentKey = 'zoolfast_payment_id';

  // v0.7.0 extended keys.
  static const _kCityKey = 'zoolfast_city_name';
  static const _kAccountsKey = 'zoolfast_accounts';
  static const _kSessionUserIdKey = 'zoolfast_session_user_id';
  static const _kConsentsKey = 'zoolfast_consents';
  static const _kFavShopsKey = 'zoolfast_fav_shops_by_user';
  static const _kFavProductsKey = 'zoolfast_fav_products_by_user';
  static const _kNotificationsKey = 'zoolfast_notifications';
  static const _kTransactionsKey = 'zoolfast_transactions';
  static const _kTicketsKey = 'zoolfast_support_tickets';
  static const _kCityRequestsKey = 'zoolfast_city_requests';

  Country _country = kCountries.first;
  String _cityName = kCountries.first.defaultCity;
  String _deliveryAddress = '';
  String _paymentMethodId = 'bankak';
  String _searchQuery = '';
  String _appliedCouponCode = '';

  final List<CartLine> _cart = [];
  final List<OrderRecord> _orders = [];
  final List<UserAccount> _accounts = [];
  final List<ConsentRecord> _consents = [];
  final Map<String, Set<String>> _favShopsByUser = {};
  final Map<String, Set<String>> _favProductsByUser = {};
  final List<AppNotification> _notifications = [];
  final List<TransactionRecord> _transactions = [];
  final List<SupportTicket> _tickets = [];
  final List<CityRequest> _cityRequests = [];
  final Map<String, OtpChallenge> _otpChallenges = {};

  String? _sessionUserId;
  bool _hydrated = false;
  bool _isSubmittingOrder = false;
  Future<void> _lastPersist = Future.value();

  Country get country => _country;
  String get cityName => _cityName;
  String get deliveryAddress => _deliveryAddress;
  String get searchQuery => _searchQuery;
  String get appliedCouponCode => _appliedCouponCode;
  bool get isHydrated => _hydrated;
  bool get isSubmittingOrder => _isSubmittingOrder;

  List<CartLine> get cart => List.unmodifiable(_cart);
  List<UserAccount> get accounts => List.unmodifiable(_accounts);
  List<ConsentRecord> get consents => List.unmodifiable(_consents);
  List<CityRequest> get cityRequests => List.unmodifiable(_cityRequests);

  String get activeAccountId => _sessionUserId ?? 'guest';
  bool get isLoggedIn => currentUser != null;

  UserAccount? get currentUser {
    if (_sessionUserId == null) return null;
    for (final account in _accounts) {
      if (account.id == _sessionUserId) return account;
    }
    return null;
  }

  /// Orders scoped strictly to the active account (guest orders stay scoped to guest).
  List<OrderRecord> get orders => _orders
      .where((o) => o.accountId == activeAccountId)
      .toList(growable: false);

  List<TransactionRecord> get transactions {
    final userOrderIds = orders.map((o) => o.id).toSet();
    return _transactions
        .where((t) => userOrderIds.contains(t.orderId))
        .toList(growable: false);
  }

  List<AppNotification> get notifications => _notifications
      .where((n) => n.accountId == 'all' || n.accountId == activeAccountId)
      .toList(growable: false);

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  List<SupportTicket> get supportTickets => _tickets
      .where((t) => t.accountId == activeAccountId)
      .toList(growable: false);

  Set<String> get favoriteShopIds =>
      Set.unmodifiable(_favShopsByUser[activeAccountId] ?? const <String>{});

  Set<String> get favoriteProductIds =>
      Set.unmodifiable(_favProductsByUser[activeAccountId] ?? const <String>{});

  ConsentRecord? get latestConsentForCurrentUser {
    final uid = activeAccountId;
    final matching = _consents.where((c) => c.accountId == uid).toList();
    if (matching.isEmpty) return null;
    matching.sort((a, b) => b.acceptedAt.compareTo(a.acceptedAt));
    return matching.first;
  }

  bool get needsTermsReconsent {
    final user = currentUser;
    if (user == null) return false;
    return user.termsVersionAccepted != AppConfig.termsVersion;
  }

  PaymentMethod get selectedPaymentMethod {
    final available = paymentMethodsForCountry(_country)
        .where((m) => m.isAvailable)
        .toList();
    if (available.isEmpty) return kPaymentMethods.first;
    return available.firstWhere(
      (m) => m.id == _paymentMethodId,
      orElse: () => available.first,
    );
  }

  Coupon? get appliedCoupon {
    if (_appliedCouponCode.isEmpty) return null;
    return couponByCode(_appliedCouponCode);
  }

  int get cartItemCount =>
      _cart.fold(0, (sum, line) => sum + line.quantity);

  int quantityOf(String productId, {String option = ''}) {
    final key = option.isEmpty ? productId : '$productId::$option';
    for (final line in _cart) {
      if (line.lineKey == key) return line.quantity;
    }
    return 0;
  }

  double get subtotalLocal =>
      _cart.fold(0, (sum, line) => sum + line.lineTotalLocal);

  double get deliveryFeeLocal {
    if (_cart.isEmpty) return 0;
    final coupon = appliedCoupon;
    if (coupon != null && coupon.freeDelivery && _isCouponEligible(coupon)) {
      return 0;
    }
    if (subtotalLocal >= _country.freeDeliveryThreshold) {
      return 0;
    }
    return _country.baseDeliveryFee;
  }

  double get discountLocal {
    if (_cart.isEmpty) return 0;
    final coupon = appliedCoupon;
    if (coupon == null || coupon.percentOff <= 0) return 0;
    if (!_isCouponEligible(coupon)) return 0;
    final raw = subtotalLocal * (coupon.percentOff / 100.0);
    return _roundForCountry(raw);
  }

  double get totalLocal {
    final total = subtotalLocal + deliveryFeeLocal - discountLocal;
    return total < 0 ? 0 : _roundForCountry(total);
  }

  double _roundForCountry(double value) {
    if (_country.decimalDigits == 0) return value.roundToDouble();
    final factor = _country.decimalDigits == 2 ? 100.0 : 10.0;
    return (value * factor).round() / factor;
  }

  bool _isCouponEligible(Coupon coupon) {
    if (coupon.cityOnly != null && coupon.cityOnly != _cityName) {
      return false;
    }
    if (subtotalLocal < coupon.minOrderFor(_country.code)) {
      return false;
    }
    return true;
  }

  Future<void> flushPersistence() => _lastPersist;

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCountry = prefs.getString(_kCountryKey);
      if (savedCountry != null) {
        _country = countryByCode(savedCountry);
      }
      final savedCity = prefs.getString(_kCityKey);
      final validCities = citiesForCountry(_country.code);
      if (savedCity != null &&
          validCities.any((c) => c.name == savedCity)) {
        _cityName = savedCity;
      } else {
        _cityName = _country.defaultCity;
      }
      _deliveryAddress = prefs.getString(_kAddressKey) ?? '';
      final savedPayment = prefs.getString(_kPaymentKey);
      if (savedPayment != null) {
        _paymentMethodId = savedPayment;
      } else {
        _paymentMethodId = selectedPaymentMethod.id;
      }

      _loadList(prefs, _kCartKey, _cart, CartLine.fromJson,
          filter: (l) => l.quantity > 0);
      _loadList(prefs, _kOrdersKey, _orders, OrderRecord.fromJson);
      _loadList(prefs, _kAccountsKey, _accounts, UserAccount.fromJson);
      _loadList(prefs, _kConsentsKey, _consents, ConsentRecord.fromJson);
      _loadList(
          prefs, _kNotificationsKey, _notifications, AppNotification.fromJson);
      _loadList(
          prefs, _kTransactionsKey, _transactions, TransactionRecord.fromJson);
      _loadList(prefs, _kTicketsKey, _tickets, SupportTicket.fromJson);
      _loadList(prefs, _kCityRequestsKey, _cityRequests, CityRequest.fromJson);

      _loadFavoritesMap(prefs, _kFavShopsKey, _favShopsByUser);
      _loadFavoritesMap(prefs, _kFavProductsKey, _favProductsByUser);

      final savedSession = prefs.getString(_kSessionUserIdKey);
      if (savedSession != null && _accounts.any((a) => a.id == savedSession)) {
        _sessionUserId = savedSession;
      } else {
        _sessionUserId = null;
      }

      // Seed welcome/offer notifications once so the notifications center is immediately useful.
      if (_notifications.isEmpty) {
        _seedInitialNotifications();
      }
    } catch (_) {
      if (_notifications.isEmpty) {
        _seedInitialNotifications();
      }
    } finally {
      _hydrated = true;
      notifyListeners();
    }
  }

  void _loadList<T>(
    SharedPreferences prefs,
    String key,
    List<T> target,
    T Function(Map<String, dynamic>) fromJson, {
    bool Function(T)? filter,
  }) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    target.clear();
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final parsed = fromJson(item);
        if (filter == null || filter(parsed)) {
          target.add(parsed);
        }
      }
    }
  }

  void _loadFavoritesMap(
    SharedPreferences prefs,
    String key,
    Map<String, Set<String>> target,
  ) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    target.clear();
    decoded.forEach((uid, value) {
      if (value is List) {
        target[uid] = value.whereType<String>().toSet();
      }
    });
  }

  void _seedInitialNotifications() {
    final now = DateTime.now();
    _notifications.addAll([
      AppNotification(
        id: 'notif-welcome-offer',
        accountId: 'all',
        type: NotificationType.offer,
        title: 'عرض اليوم في ZOOLFAST',
        body: 'استخدم الكوبون WINTER15 للحصول على خصم موسمي 15% على الطلبات المؤهلة.',
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      AppNotification(
        id: 'notif-free-delivery',
        accountId: 'all',
        type: NotificationType.discount,
        title: 'توصيل مجاني!',
        body: 'جرّب الكود FREEDEL أو اطلب بقيمة تتجاوز حد التوصيل المجاني لمدينتك.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'notif-v07',
        accountId: 'all',
        type: NotificationType.update,
        title: 'مرحباً بك في الإصدار v${AppConfig.appVersion}',
        body: 'تمت إضافة 6 دول بمدنها الكاملة، 8 تصنيفات، المفضلة، الكوبونات، ونظام الحسابات.',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ]);
  }

  void _persist() {
    final countryCode = _country.code;
    final cityName = _cityName;
    final address = _deliveryAddress;
    final paymentId = _paymentMethodId;
    final sessionId = _sessionUserId;
    final cartJson = jsonEncode(_cart.map((e) => e.toJson()).toList());
    final ordersJson = jsonEncode(_orders.map((e) => e.toJson()).toList());
    final accountsJson = jsonEncode(_accounts.map((e) => e.toJson()).toList());
    final consentsJson = jsonEncode(_consents.map((e) => e.toJson()).toList());
    final notificationsJson =
        jsonEncode(_notifications.map((e) => e.toJson()).toList());
    final transactionsJson =
        jsonEncode(_transactions.map((e) => e.toJson()).toList());
    final ticketsJson = jsonEncode(_tickets.map((e) => e.toJson()).toList());
    final cityReqJson =
        jsonEncode(_cityRequests.map((e) => e.toJson()).toList());
    final favShopsJson = jsonEncode(
      _favShopsByUser.map((k, v) => MapEntry(k, v.toList())),
    );
    final favProductsJson = jsonEncode(
      _favProductsByUser.map((k, v) => MapEntry(k, v.toList())),
    );

    _lastPersist = _lastPersist.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kCountryKey, countryCode);
        await prefs.setString(_kCityKey, cityName);
        await prefs.setString(_kAddressKey, address);
        await prefs.setString(_kPaymentKey, paymentId);
        if (sessionId == null) {
          await prefs.remove(_kSessionUserIdKey);
        } else {
          await prefs.setString(_kSessionUserIdKey, sessionId);
        }
        await prefs.setString(_kCartKey, cartJson);
        await prefs.setString(_kOrdersKey, ordersJson);
        await prefs.setString(_kAccountsKey, accountsJson);
        await prefs.setString(_kConsentsKey, consentsJson);
        await prefs.setString(_kNotificationsKey, notificationsJson);
        await prefs.setString(_kTransactionsKey, transactionsJson);
        await prefs.setString(_kTicketsKey, ticketsJson);
        await prefs.setString(_kCityRequestsKey, cityReqJson);
        await prefs.setString(_kFavShopsKey, favShopsJson);
        await prefs.setString(_kFavProductsKey, favProductsJson);
      } catch (_) {
        // Ignore persistence errors in restricted test environments.
      }
    });
  }

  // ==================== Country & City ====================

  void selectCountry(Country value, {bool keepCartIfSame = true}) {
    final changed = value.code != _country.code;
    _country = value;
    _cityName = value.defaultCity;

    final user = currentUser;
    if (user != null) {
      user.countryCode = value.code;
      user.cityName = value.defaultCity;
    }

    // Re-validate payment method for the new country.
    final available = paymentMethodsForCountry(value)
        .where((m) => m.isAvailable)
        .toList();
    if (available.isNotEmpty &&
        !available.any((m) => m.id == _paymentMethodId)) {
      _paymentMethodId = available.first.id;
    }

    // Independent per-country pricing: clear cart only when currency changes
    // so prices from one market are never mixed with another market.
    if (changed && _cart.isNotEmpty) {
      _cart.clear();
      _appliedCouponCode = '';
    }

    notifyListeners();
    _persist();
  }

  void selectCity(String newCityName) {
    _cityName = newCityName.trim();
    final user = currentUser;
    if (user != null) {
      user.cityName = _cityName;
    }
    notifyListeners();
    _persist();
  }

  ActionResult submitCityRequest({
    required String cityName,
    required String regionName,
  }) {
    final cleanCity = cityName.trim();
    if (cleanCity.length < 2) {
      return const ActionResult.error('يرجى إدخال اسم المدينة بشكل صحيح');
    }
    _cityRequests.insert(
      0,
      CityRequest(
        countryCode: _country.code,
        cityName: cleanCity,
        regionName: regionName.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _addNotification(
      accountId: activeAccountId,
      type: NotificationType.update,
      title: 'تم استلام طلب إضافة مدينة',
      body: 'شكراً لك! تم تسجيل طلب إضافة "$cleanCity" (${_country.name}) لمراجعته.',
    );
    notifyListeners();
    _persist();
    return const ActionResult.ok('تم إرسال طلب إضافة المدينة بنجاح');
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

  void selectPaymentMethod(String methodId) {
    final method = kPaymentMethods.firstWhere(
      (m) => m.id == methodId,
      orElse: () => selectedPaymentMethod,
    );
    if (!method.isAvailable) return;
    _paymentMethodId = method.id;
    notifyListeners();
    _persist();
  }

  // ==================== Auth & OTP ====================

  OtpChallenge? getOtpChallenge(String target) =>
      _otpChallenges[target.trim().toLowerCase()];

  ActionResult requestOtp({
    required String target,
    required OtpChannel channel,
    DateTime? now,
    Duration expiry = AuthService.otpExpiryDuration,
    Duration resendCooldown = AuthService.otpResendCooldown,
  }) {
    final normalized = target.trim().toLowerCase();
    final checkNow = now ?? DateTime.now();
    if (channel == OtpChannel.email && !AuthService.isValidEmail(normalized)) {
      return const ActionResult.error('صيغة البريد الإلكتروني غير صحيحة');
    }
    if (channel == OtpChannel.phone && normalized.length < 9) {
      return const ActionResult.error('رقم الهاتف غير مكتمل');
    }

    final existing = _otpChallenges[normalized];
    if (existing != null && !existing.canResendAt(checkNow)) {
      final secs =
          existing.resendAllowedAt.difference(checkNow).inSeconds.clamp(1, 120);
      return ActionResult.error(
        'يمكنك إعادة إرسال الرمز بعد $secs ثانية',
      );
    }

    final challenge = AuthService.createChallenge(
      target: normalized,
      channel: channel,
      now: checkNow,
      expiry: expiry,
      resendCooldown: resendCooldown,
    );
    _otpChallenges[normalized] = challenge;

    // Surface OTP inside in-app notifications center for transparent local testing
    // (real SMS/Email delivery requires configuring an external provider).
    _addNotification(
      accountId: 'all',
      type: NotificationType.auth,
      title: channel == OtpChannel.email
          ? 'رمز التحقق عبر البريد (وضع محلي)'
          : 'رمز التحقق عبر SMS (وضع محلي)',
      body: 'رمز التحقق الخاص بـ $normalized هو: ${challenge.code} — صالح لدقيقتين ولمرة واحدة فقط.',
    );
    notifyListeners();
    _persist();
    return ActionResult.ok(challenge.code);
  }

  OtpVerifyResult verifyOtp({
    required String target,
    required String code,
    DateTime? now,
  }) {
    final normalized = target.trim().toLowerCase();
    final challenge = _otpChallenges[normalized];
    return AuthService.verifyChallenge(
      challenge: challenge,
      inputCode: code,
      now: now,
    );
  }

  ActionResult registerAccount({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String countryCode,
    required String cityName,
    required bool acceptedTerms,
    List<AuthProviderType> providers = const [AuthProviderType.email],
    bool emailVerified = false,
    bool phoneVerified = false,
  }) {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();

    if (cleanName.length < 3) {
      return const ActionResult.error('يرجى إدخال الاسم الكامل (3 أحرف على الأقل)');
    }
    if (!AuthService.isValidEmail(cleanEmail)) {
      return const ActionResult.error('يرجى إدخال بريد إلكتروني صحيح');
    }
    if (cleanPhone.isEmpty || cleanPhone.length < 8) {
      return const ActionResult.error('يرجى إدخال رقم هاتف صحيح مع مفتاح الدولة');
    }
    if (password.length < 6) {
      return const ActionResult.error('كلمة المرور يجب أن تكون 6 أحرف على الأقل');
    }
    if (!acceptedTerms) {
      return const ActionResult.error(
        'يجب الموافقة على الشروط والأحكام وسياسة الخصوصية لإتمام التسجيل',
      );
    }

    // Prevent duplicate accounts by email or phone.
    if (_accounts.any((a) => a.email.toLowerCase() == cleanEmail)) {
      return const ActionResult.error('يوجد حساب مسجّل بهذا البريد الإلكتروني مسبقاً');
    }
    if (_accounts.any((a) => a.phone == cleanPhone)) {
      return const ActionResult.error('يوجد حساب مسجّل برقم الهاتف هذا مسبقاً');
    }

    final now = DateTime.now();
    final accountId = 'USR-${now.microsecondsSinceEpoch}';
    final salt = AuthService.generateSalt();
    final hash = AuthService.hashPassword(password, salt);

    final account = UserAccount(
      id: accountId,
      fullName: cleanName,
      email: cleanEmail,
      phone: cleanPhone,
      countryCode: countryCode,
      cityName: cityName,
      passwordHash: hash,
      salt: salt,
      providers: List<AuthProviderType>.from(providers),
      createdAt: now,
      emailVerified: emailVerified,
      phoneVerified: phoneVerified,
      termsVersionAccepted: AppConfig.termsVersion,
    );

    _accounts.add(account);
    _consents.add(
      ConsentRecord(
        accountId: accountId,
        termsVersion: AppConfig.termsVersion,
        acceptedAt: now,
      ),
    );
    _sessionUserId = accountId;
    selectCountry(countryByCode(countryCode));
    selectCity(cityName);

    _addNotification(
      accountId: accountId,
      type: NotificationType.auth,
      title: 'مرحباً بك يا $cleanName في ZOOLFAST',
      body: 'تم إنشاء حسابك وحفظ موافقتك على الشروط والأحكام (إصدار ${AppConfig.termsVersion}).',
    );
    notifyListeners();
    _persist();
    return const ActionResult.ok('تم إنشاء الحساب بنجاح');
  }

  ActionResult loginWithEmailPassword({
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    UserAccount? found;
    for (final a in _accounts) {
      if (a.email.toLowerCase() == cleanEmail) {
        found = a;
        break;
      }
    }
    if (found == null) {
      return const ActionResult.error('لا يوجد حساب مسجّل بهذا البريد الإلكتروني');
    }
    if (!AuthService.verifyPassword(password, found)) {
      return const ActionResult.error('كلمة المرور غير صحيحة');
    }
    _activateSession(found, 'تم تسجيل الدخول عبر البريد الإلكتروني');
    return const ActionResult.ok('تم تسجيل الدخول بنجاح');
  }

  ActionResult loginWithEmailOtp({
    required String email,
    required String code,
    DateTime? now,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final result = verifyOtp(target: cleanEmail, code: code, now: now);
    if (result != OtpVerifyResult.success) {
      return ActionResult.error(result.message);
    }
    UserAccount? found;
    for (final a in _accounts) {
      if (a.email.toLowerCase() == cleanEmail) {
        found = a;
        break;
      }
    }
    if (found == null) {
      return const ActionResult.error(
        'تم التحقق من الرمز، لكن لا يوجد حساب بهذا البريد — أكمل إنشاء حساب جديد',
      );
    }
    found.emailVerified = true;
    if (!found.providers.contains(AuthProviderType.email)) {
      found.providers.add(AuthProviderType.email);
    }
    _activateSession(found, 'تم تسجيل الدخول والتحقق عبر البريد الإلكتروني');
    return const ActionResult.ok('تم التحقق وتسجيل الدخول بنجاح');
  }

  ActionResult loginWithPhoneOtp({
    required String normalizedPhone,
    required String code,
    DateTime? now,
  }) {
    final result = verifyOtp(target: normalizedPhone, code: code, now: now);
    if (result != OtpVerifyResult.success) {
      return ActionResult.error(result.message);
    }
    UserAccount? found;
    for (final a in _accounts) {
      if (a.phone == normalizedPhone) {
        found = a;
        break;
      }
    }
    if (found == null) {
      return const ActionResult.error(
        'تم التحقق من الرقم، لكن لا يوجد حساب مرتبط به — أكمل إنشاء حساب جديد',
      );
    }
    found.phoneVerified = true;
    if (!found.providers.contains(AuthProviderType.phone)) {
      found.providers.add(AuthProviderType.phone);
    }
    _activateSession(found, 'تم تسجيل الدخول والتحقق عبر رقم الهاتف');
    return const ActionResult.ok('تم التحقق وتسجيل الدخول بنجاح');
  }

  /// Completes Google sign-in after official OAuth or local test selection.
  /// Extra email OTP verification is intentionally kept separate from OAuth.
  ActionResult completeGoogleSignIn({
    required String googleEmail,
    required String googleName,
    required bool acceptedTerms,
    bool requireExtraEmailOtp = false,
  }) {
    final cleanEmail = googleEmail.trim().toLowerCase();
    if (!AuthService.isValidEmail(cleanEmail)) {
      return const ActionResult.error('بريد حساب Google غير صالح');
    }

    UserAccount? existing;
    for (final a in _accounts) {
      if (a.email.toLowerCase() == cleanEmail) {
        existing = a;
        break;
      }
    }

    if (existing != null) {
      if (!existing.providers.contains(AuthProviderType.google)) {
        existing.providers.add(AuthProviderType.google);
      }
      if (!requireExtraEmailOtp) {
        existing.emailVerified = true;
      }
      _activateSession(
        existing,
        'تم تسجيل الدخول باستخدام Google (${existing.email})',
      );
      return const ActionResult.ok('تم تسجيل الدخول بحساب Google');
    }

    if (!acceptedTerms) {
      return const ActionResult.error(
        'يجب الموافقة على الشروط والأحكام وسياسة الخصوصية قبل إنشاء الحساب',
      );
    }

    final now = DateTime.now();
    final salt = AuthService.generateSalt();
    final accountId = 'USR-${now.microsecondsSinceEpoch}';
    final account = UserAccount(
      id: accountId,
      fullName: googleName.trim().isEmpty ? cleanEmail.split('@').first : googleName.trim(),
      email: cleanEmail,
      phone: '',
      countryCode: _country.code,
      cityName: _cityName,
      passwordHash: AuthService.hashPassword(AuthService.generateSalt(24), salt),
      salt: salt,
      providers: [AuthProviderType.google],
      createdAt: now,
      emailVerified: !requireExtraEmailOtp,
      termsVersionAccepted: AppConfig.termsVersion,
    );
    _accounts.add(account);
    _consents.add(
      ConsentRecord(
        accountId: accountId,
        termsVersion: AppConfig.termsVersion,
        acceptedAt: now,
      ),
    );
    _activateSession(
      account,
      requireExtraEmailOtp
          ? 'تم إنشاء حساب Google — بانتظار التحقق الإضافي بالبريد'
          : 'تم إنشاء حسابك عبر Google بنجاح',
    );
    return const ActionResult.ok('تم إنشاء الحساب عبر Google بنجاح');
  }

  void _activateSession(UserAccount account, String message) {
    _sessionUserId = account.id;
    _country = countryByCode(account.countryCode);
    final validCities = citiesForCountry(_country.code);
    if (validCities.any((c) => c.name == account.cityName)) {
      _cityName = account.cityName;
    } else {
      _cityName = _country.defaultCity;
    }
    _addNotification(
      accountId: account.id,
      type: NotificationType.auth,
      title: 'تسجيل دخول جديد',
      body: message,
    );
    notifyListeners();
    _persist();
  }

  ActionResult updateProfile({
    required String fullName,
    required String phone,
    required String cityName,
  }) {
    final user = currentUser;
    if (user == null) {
      return const ActionResult.error('يرجى تسجيل الدخول أولاً');
    }
    final cleanName = fullName.trim();
    if (cleanName.length < 3) {
      return const ActionResult.error('الاسم يجب أن يكون 3 أحرف على الأقل');
    }
    final cleanPhone = phone.trim();
    if (cleanPhone.isNotEmpty &&
        _accounts.any((a) => a.id != user.id && a.phone == cleanPhone)) {
      return const ActionResult.error('رقم الهاتف مرتبط بحساب آخر بالفعل');
    }
    user.fullName = cleanName;
    user.phone = cleanPhone;
    user.cityName = cityName;
    _cityName = cityName;
    notifyListeners();
    _persist();
    return const ActionResult.ok('تم تحديث بيانات الحساب بنجاح');
  }

  void acceptUpdatedTerms() {
    final user = currentUser;
    if (user == null) return;
    final now = DateTime.now();
    user.termsVersionAccepted = AppConfig.termsVersion;
    _consents.add(
      ConsentRecord(
        accountId: user.id,
        termsVersion: AppConfig.termsVersion,
        acceptedAt: now,
      ),
    );
    notifyListeners();
    _persist();
  }

  void logout() {
    _sessionUserId = null;
    notifyListeners();
    _persist();
  }

  void deleteCurrentAccount() {
    final uid = _sessionUserId;
    if (uid == null) return;
    _accounts.removeWhere((a) => a.id == uid);
    _consents.removeWhere((c) => c.accountId == uid);
    _favShopsByUser.remove(uid);
    _favProductsByUser.remove(uid);
    _notifications.removeWhere((n) => n.accountId == uid);
    _sessionUserId = null;
    notifyListeners();
    _persist();
  }

  // ==================== Cart & Coupons ====================

  void addProduct(Shop shop, Product product, {ProductOption? option}) {
    if (!product.isAvailable) return;
    final basePrice = product.priceForCountry(_country.code);
    if (basePrice == null) return;
    final extra = option?.extraForCountry(_country.code) ?? 0;
    final unitPrice = basePrice + extra;
    final optLabel = option?.label ?? '';
    final key = optLabel.isEmpty ? product.id : '${product.id}::$optLabel';

    final existingIndex = _cart.indexWhere((line) => line.lineKey == key);
    if (existingIndex >= 0) {
      _cart[existingIndex].quantity += 1;
    } else {
      _cart.add(
        CartLine(
          shopId: shop.id,
          shopName: shop.name,
          productId: product.id,
          productName: product.name,
          unitPriceLocal: unitPrice,
          quantity: 1,
          selectedOption: optLabel,
          currencyCode: _country.currency,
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

  void decrementProductById(String productId, {String option = ''}) {
    final key = option.isEmpty ? productId : '$productId::$option';
    final index = _cart.indexWhere((line) => line.lineKey == key);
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
    _appliedCouponCode = '';
    notifyListeners();
    _persist();
  }

  ActionResult applyCoupon(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return const ActionResult.error('أدخل رمز الكوبون أولاً');
    }
    final coupon = couponByCode(code);
    if (coupon == null) {
      return const ActionResult.error('رمز الكوبون غير صحيح أو غير موجود');
    }
    if (coupon.cityOnly != null && coupon.cityOnly != _cityName) {
      return ActionResult.error(
        'هذا الكوبون مخصص لمدينة ${coupon.cityOnly} فقط',
      );
    }
    final minOrder = coupon.minOrderFor(_country.code);
    if (subtotalLocal < minOrder) {
      return ActionResult.error(
        'الحد الأدنى لتطبيق الكوبون هو ${_country.formatAmount(minOrder)}',
      );
    }
    _appliedCouponCode = coupon.code;
    notifyListeners();
    return ActionResult.ok('تم تطبيق الكوبون ${coupon.code}: ${coupon.title}');
  }

  void removeCoupon() {
    _appliedCouponCode = '';
    notifyListeners();
  }

  // ==================== Orders & Transactions ====================

  OrderRecord? checkout({
    String? addressOverride,
    String? referenceNote,
  }) {
    if (_cart.isEmpty || _isSubmittingOrder) return null;
    final method = selectedPaymentMethod;
    if (!method.isAvailable) return null;

    _isSubmittingOrder = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final datePart =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final suffix =
          now.microsecondsSinceEpoch.toString().substring(10);
      final orderId = 'ZF-$datePart-$suffix';
      final txId = 'TX-$datePart-$suffix';

      final address = (addressOverride?.trim().isNotEmpty ?? false)
          ? addressOverride!.trim()
          : (_deliveryAddress.isNotEmpty
              ? _deliveryAddress
              : '$_cityName — توصيل سريع');

      final payStatus = method.requiresVerification
          ? TransactionStatus.pendingVerification
          : TransactionStatus.cashOnDeliveryDue;

      final subtotal = subtotalLocal;
      final delivery = deliveryFeeLocal;
      final discount = discountLocal;
      final total = totalLocal;
      final cleanRef = referenceNote?.trim() ?? '';

      final record = OrderRecord(
        id: orderId,
        accountId: activeAccountId,
        createdAt: now,
        countryCode: _country.code,
        cityName: _cityName,
        currencySymbol: _country.symbol,
        subtotalLocal: subtotal,
        deliveryFeeLocal: delivery,
        discountLocal: discount,
        totalLocal: total,
        paymentMethodId: method.id,
        paymentMethodLabel: method.label,
        paymentStatus: payStatus,
        deliveryAddress: address,
        status: OrderStatus.pendingConfirmation,
        couponCode: discount > 0 || (appliedCoupon?.freeDelivery ?? false)
            ? _appliedCouponCode
            : '',
        transactionId: txId,
        paymentReference: cleanRef,
        items: _cart
            .map(
              (l) => CartLine(
                shopId: l.shopId,
                shopName: l.shopName,
                productId: l.productId,
                productName: l.productName,
                unitPriceLocal: l.unitPriceLocal,
                quantity: l.quantity,
                selectedOption: l.selectedOption,
                currencyCode: l.currencyCode,
              ),
            )
            .toList(),
      );

      _transactions.insert(
        0,
        TransactionRecord(
          id: txId,
          orderId: orderId,
          methodId: method.id,
          methodLabel: method.label,
          amount: total,
          currencyCode: _country.currency,
          currencySymbol: _country.symbol,
          status: payStatus,
          createdAt: now,
          referenceNumber: cleanRef,
        ),
      );

      if (addressOverride != null && addressOverride.trim().isNotEmpty) {
        _deliveryAddress = addressOverride.trim();
      }
      _orders.insert(0, record);
      _cart.clear();
      _appliedCouponCode = '';

      _addNotification(
        accountId: activeAccountId,
        type: NotificationType.order,
        title: 'تم استلام طلبك $orderId',
        body: 'الإجمالي: ${_country.formatAmount(total)} · الحالة: بانتظار التأكيد · الدفع: ${payStatus.label}.',
      );
      _persist();
      return record;
    } finally {
      _isSubmittingOrder = false;
      notifyListeners();
    }
  }

  ActionResult cancelOrder(String orderId) {
    final index = _orders.indexWhere(
      (o) => o.id == orderId && o.accountId == activeAccountId,
    );
    if (index < 0) return const ActionResult.error('الطلب غير موجود');
    final order = _orders[index];
    if (!order.status.canCancel) {
      return const ActionResult.error('لا يمكن إلغاء الطلب في مرحلته الحالية');
    }
    order.status = OrderStatus.cancelled;
    _addNotification(
      accountId: activeAccountId,
      type: NotificationType.status,
      title: 'تم إلغاء الطلب ${order.id}',
      body: 'حالة الطلب الآن: ملغي.',
    );
    notifyListeners();
    _persist();
    return const ActionResult.ok('تم إلغاء الطلب');
  }

  void reorder(OrderRecord order) {
    for (final item in order.items) {
      final existingIndex =
          _cart.indexWhere((line) => line.lineKey == item.lineKey);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += item.quantity;
      } else {
        _cart.add(
          CartLine(
            shopId: item.shopId,
            shopName: item.shopName,
            productId: item.productId,
            productName: item.productName,
            unitPriceLocal: item.unitPriceLocal,
            quantity: item.quantity,
            selectedOption: item.selectedOption,
            currencyCode: item.currencyCode,
          ),
        );
      }
    }
    notifyListeners();
    _persist();
  }

  void clearOrders() {
    _orders.removeWhere((o) => o.accountId == activeAccountId);
    notifyListeners();
    _persist();
  }

  // ==================== Favorites ====================

  bool isShopFavorite(String shopId) =>
      _favShopsByUser[activeAccountId]?.contains(shopId) ?? false;

  bool isProductFavorite(String productId) =>
      _favProductsByUser[activeAccountId]?.contains(productId) ?? false;

  void toggleFavoriteShop(String shopId) {
    final set = _favShopsByUser.putIfAbsent(activeAccountId, () => <String>{});
    if (!set.add(shopId)) {
      set.remove(shopId);
    }
    notifyListeners();
    _persist();
  }

  void toggleFavoriteProduct(String productId) {
    final set =
        _favProductsByUser.putIfAbsent(activeAccountId, () => <String>{});
    if (!set.add(productId)) {
      set.remove(productId);
    }
    notifyListeners();
    _persist();
  }

  // ==================== Notifications & Support ====================

  void _addNotification({
    required String accountId,
    required NotificationType type,
    required String title,
    required String body,
  }) {
    final now = DateTime.now();
    _notifications.insert(
      0,
      AppNotification(
        id: 'NTF-${now.microsecondsSinceEpoch}',
        accountId: accountId,
        type: type,
        title: title,
        body: body,
        createdAt: now,
      ),
    );
  }

  void markNotificationRead(String id) {
    for (final n in _notifications) {
      if (n.id == id) {
        n.isRead = true;
        notifyListeners();
        _persist();
        return;
      }
    }
  }

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      if (n.accountId == 'all' || n.accountId == activeAccountId) {
        n.isRead = true;
      }
    }
    notifyListeners();
    _persist();
  }

  ActionResult submitSupportTicket({
    required String subject,
    required String message,
    String orderId = '',
  }) {
    if (subject.trim().length < 3) {
      return const ActionResult.error('يرجى كتابة عنوان واضح للبلاغ');
    }
    if (message.trim().length < 6) {
      return const ActionResult.error('يرجى توضيح تفاصيل المشكلة');
    }
    final now = DateTime.now();
    final ticketId = 'SUP-${now.millisecondsSinceEpoch.toString().substring(7)}';
    _tickets.insert(
      0,
      SupportTicket(
        id: ticketId,
        accountId: activeAccountId,
        subject: subject.trim(),
        message: message.trim(),
        orderId: orderId.trim(),
        createdAt: now,
      ),
    );
    _addNotification(
      accountId: activeAccountId,
      type: NotificationType.order,
      title: 'تم تسجيل بلاغ الدعم $ticketId',
      body: orderId.isEmpty
          ? subject.trim()
          : 'مرتبط بالطلب $orderId — ${subject.trim()}',
    );
    notifyListeners();
    _persist();
    return ActionResult.ok('تم إرسال البلاغ بنجاح ($ticketId)');
  }

  // ==================== Search & Discovery ====================

  List<Shop> searchShops(
    String query, {
    String? categoryId,
    bool freeDeliveryOnly = false,
    bool dailyOffersOnly = false,
    bool openOnly = false,
    String sortBy = 'popular',
  }) {
    final q = query.trim().toLowerCase();
    final list = kShops.where((shop) {
      if (!shop.servesCountry(_country.code)) return false;
      if (categoryId != null && shop.categoryId != categoryId) return false;
      if (freeDeliveryOnly && !shop.hasFreeDelivery) return false;
      if (dailyOffersOnly && !shop.hasDailyOffer) return false;
      if (openOnly && !shop.isOpen) return false;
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

    switch (sortBy) {
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'fastest':
        list.sort((a, b) => a.deliveryMinutes.compareTo(b.deliveryMinutes));
        break;
      default:
        list.sort((a, b) => b.orderCount.compareTo(a.orderCount));
    }
    return list;
  }

  String exportSafeBackupJson() {
    final user = currentUser;
    return jsonEncode({
      'app': AppConfig.appName,
      'version': AppConfig.appVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'country': _country.code,
      'city': _cityName,
      'account': user?.toSafeJson(),
      'consent': latestConsentForCurrentUser?.toJson(),
      'ordersCount': orders.length,
      'orders': orders.map((e) => e.toJson()).toList(),
      'favoriteShops': favoriteShopIds.toList(),
      'favoriteProducts': favoriteProductIds.toList(),
    });
  }
}
