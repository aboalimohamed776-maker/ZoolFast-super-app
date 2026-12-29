import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zoolfast/config/app_config.dart';
import 'package:zoolfast/data/geography_data.dart';
import 'package:zoolfast/data/legal_texts.dart';
import 'package:zoolfast/data/mock_data.dart';
import 'package:zoolfast/main.dart';
import 'package:zoolfast/models/models.dart';
import 'package:zoolfast/screens/auth_page.dart';
import 'package:zoolfast/screens/legal_pages.dart';
import 'package:zoolfast/screens/location_picker_page.dart';
import 'package:zoolfast/services/auth_service.dart';
import 'package:zoolfast/services/update_service.dart';
import 'package:zoolfast/state/zool_store.dart';
import 'package:zoolfast/widgets/brand_widgets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Auth, OTP, Session & Legal Consent (Tests 1-12)', () {
    test('enforces mandatory terms consent and prevents duplicate accounts', () async {
      final store = ZoolStore();
      await store.loadFromStorage();

      // 10. Rejects registration without consent
      final blocked = store.registerAccount(
        fullName: 'محمد أحمد',
        email: 'user@example.com',
        phone: '+249912345678',
        password: 'password123',
        countryCode: 'SD',
        cityName: 'بورتسودان',
        acceptedTerms: false,
      );
      expect(blocked.success, isFalse);
      expect(store.isLoggedIn, isFalse);

      // 1. Creates account with salted SHA-256 hash & saves consent (12)
      final created = store.registerAccount(
        fullName: 'محمد أحمد',
        email: 'user@example.com',
        phone: '+249912345678',
        password: 'password123',
        countryCode: 'SD',
        cityName: 'بورتسودان',
        acceptedTerms: true,
      );
      expect(created.success, isTrue);
      expect(store.isLoggedIn, isTrue);
      expect(store.currentUser!.passwordHash, isNot('password123'));
      expect(store.latestConsentForCurrentUser, isNotNull);
      expect(
        store.latestConsentForCurrentUser!.termsVersion,
        AppConfig.termsVersion,
      );
      expect(
        store.latestConsentForCurrentUser!.accountId,
        store.currentUser!.id,
      );

      // Prevents duplicate email / phone
      final dupEmail = store.registerAccount(
        fullName: 'شخص آخر',
        email: 'user@example.com',
        phone: '+249999999999',
        password: 'password123',
        countryCode: 'SD',
        cityName: 'كسلا',
        acceptedTerms: true,
      );
      expect(dupEmail.success, isFalse);

      // 8. Logout & 9. Session restore across restart
      await store.flushPersistence();
      final reloaded = ZoolStore();
      await reloaded.loadFromStorage();
      expect(reloaded.isLoggedIn, isTrue);
      expect(reloaded.currentUser!.email, 'user@example.com');

      reloaded.logout();
      expect(reloaded.isLoggedIn, isFalse);
      await reloaded.flushPersistence();

      final loggedOutReload = ZoolStore();
      await loggedOutReload.loadFromStorage();
      expect(loggedOutReload.isLoggedIn, isFalse);

      // 3. Login with email & password
      final loginFail = loggedOutReload.loginWithEmailPassword(
        email: 'user@example.com',
        password: 'wrong',
      );
      expect(loginFail.success, isFalse);

      final loginOk = loggedOutReload.loginWithEmailPassword(
        email: 'user@example.com',
        password: 'password123',
      );
      expect(loginOk.success, isTrue);
    });

    test('handles Google Sign-In separated from extra email OTP', () async {
      final store = ZoolStore();
      await store.loadFromStorage();

      // Rejects new Google account without terms consent
      final denied = store.completeGoogleSignIn(
        googleEmail: 'guser@gmail.com',
        googleName: 'علي حسن',
        acceptedTerms: false,
      );
      expect(denied.success, isFalse);

      // 2. Completes Google Sign-In with optional separate email OTP requirement
      final ok = store.completeGoogleSignIn(
        googleEmail: 'guser@gmail.com',
        googleName: 'علي حسن',
        acceptedTerms: true,
        requireExtraEmailOtp: true,
      );
      expect(ok.success, isTrue);
      expect(store.currentUser!.providers, contains(AuthProviderType.google));
      expect(store.currentUser!.emailVerified, isFalse);

      // Request & verify separate email OTP
      final otpRes = store.requestOtp(
        target: 'guser@gmail.com',
        channel: OtpChannel.email,
      );
      expect(otpRes.success, isTrue);
      final verifyRes = store.loginWithEmailOtp(
        email: 'guser@gmail.com',
        code: otpRes.message,
      );
      expect(verifyRes.success, isTrue);
      expect(store.currentUser!.emailVerified, isTrue);
    });

    test('handles Email & Phone OTP send, expiry, single-use, and resend cooldown', () async {
      final store = ZoolStore();
      await store.loadFromStorage();
      store.registerAccount(
        fullName: 'سارة عثمان',
        email: 'sara@example.com',
        phone: '+249911112222',
        password: 'secret123',
        countryCode: 'SD',
        cityName: 'عطبرة',
        acceptedTerms: true,
      );
      store.logout();

      final t0 = DateTime(2026, 12, 29, 12, 0, 0);
      // 5. Send Phone OTP
      final sent = store.requestOtp(
        target: '+249911112222',
        channel: OtpChannel.phone,
        now: t0,
      );
      expect(sent.success, isTrue);
      expect(sent.message.length, 6);

      // 7. Blocks resend during cooldown
      final tooSoon = store.requestOtp(
        target: '+249911112222',
        channel: OtpChannel.phone,
        now: t0.add(const Duration(seconds: 10)),
      );
      expect(tooSoon.success, isFalse);

      // 6. Expires after 2 minutes
      final expired = store.verifyOtp(
        target: '+249911112222',
        code: sent.message,
        now: t0.add(const Duration(minutes: 3)),
      );
      expect(expired, OtpVerifyResult.expired);

      // Allows resend after cooldown
      final resent = store.requestOtp(
        target: '+249911112222',
        channel: OtpChannel.phone,
        now: t0.add(const Duration(seconds: 35)),
      );
      expect(resent.success, isTrue);

      // 4. Phone OTP login succeeds once
      final loggedIn = store.loginWithPhoneOtp(
        normalizedPhone: '+249911112222',
        code: resent.message,
        now: t0.add(const Duration(seconds: 50)),
      );
      expect(loggedIn.success, isTrue);

      // Single-use: reusing consumed code fails
      final reused = store.verifyOtp(
        target: '+249911112222',
        code: resent.message,
        now: t0.add(const Duration(seconds: 55)),
      );
      expect(reused, OtpVerifyResult.alreadyUsed);

      // Validators sanity check
      expect(AuthService.isValidEmail('bad-email'), isFalse);
      expect(AuthService.isValidPhoneDigits('123'), isFalse);
    });
  });

  group('Countries, Cities, Independent Pricing & Payments (Tests 13-23)', () {
    test('supports exact 6 countries with isolated comprehensive city lists', () {
      expect(kCountries.map((c) => c.code).toList(),
          ['SD', 'SA', 'EG', 'QA', 'JO', 'OM']);
      expect(kCountries.map((c) => c.currency).toList(),
          ['SDG', 'SAR', 'EGP', 'QAR', 'JOD', 'OMR']);

      // 14. Every country has comprehensive city entries strictly matching its code
      for (final country in kCountries) {
        final cities = citiesForCountry(country.code);
        expect(cities.length, greaterThanOrEqualTo(25));
        expect(cities.every((c) => c.countryCode == country.code), isTrue);
      }

      // 15. City search works across city & region names
      final sdSearch = searchCities('SD', 'البحر الأحمر');
      expect(sdSearch.any((c) => c.name == 'بورتسودان'), isTrue);
      expect(sdSearch.any((c) => c.name == 'الرياض'), isFalse);
    });

    test('uses independent country pricing, coupons, 7 statuses, and transactions', () async {
      final store = ZoolStore();
      await store.loadFromStorage();

      // 18 & 19. 8 official categories exist
      expect(kCategories.length, 8);

      final shop = kShops.first;
      final product = shop.products.first;
      // Independent prices in SD vs SA (not FX converted!)
      final sdPrice = product.priceForCountry('SD')!;
      final saPrice = product.priceForCountry('SA')!;
      expect(sdPrice, isNot(saPrice));

      // 20. Add product to cart in Sudan
      store.addProduct(shop, product, option: product.options.first);
      expect(store.cartItemCount, 1);
      expect(store.subtotalLocal, sdPrice);

      // 26. Apply valid coupon ZOOL10 (10% off)
      final couponRes = store.applyCoupon('ZOOL10');
      expect(couponRes.success, isTrue);
      expect(store.discountLocal, greaterThan(0));

      // 23. Sudan payment methods include Bankak / Fawry / Ocash / COD
      final sdMethods = paymentMethodsForCountry(countryByCode('SD'));
      expect(sdMethods.map((m) => m.id),
          containsAll(['bankak', 'fawry', 'ocash', 'cod']));

      // 21. Checkout creates unique order & pending verification transaction
      store.selectPaymentMethod('bankak');
      final order = store.checkout(
        addressOverride: 'بورتسودان - حي المطار',
        referenceNote: 'BK-778899',
      );
      expect(order, isNotNull);
      expect(order!.status, OrderStatus.pendingConfirmation);
      expect(order.paymentStatus, TransactionStatus.pendingVerification);
      expect(store.transactions.length, 1);
      expect(store.transactions.first.referenceNumber, 'BK-778899');
      expect(OrderStatus.values.length, 7);

      // 22. Order history & cancellation & reorder
      final cancelRes = store.cancelOrder(order.id);
      expect(cancelRes.success, isTrue);
      expect(store.orders.first.status, OrderStatus.cancelled);

      store.reorder(order);
      expect(store.cartItemCount, 1);

      // 16 & 17. Switching country updates currency and clears incompatible cart prices
      store.selectCountry(countryByCode('OM'));
      expect(store.country.currency, 'OMR');
      expect(store.cityName, 'مسقط');
      expect(store.cart, isEmpty);

      // Online card is explicitly marked unavailable until tested
      final omMethods = paymentMethodsForCountry(store.country);
      final onlineCard = omMethods.firstWhere((m) => m.id == 'online_card');
      expect(onlineCard.isAvailable, isFalse);
    });
  });

  group('Favorites, Notifications, Support & Backup (Tests 24-27)', () {
    test('toggles favorites, reads notifications, submits support ticket, and exports safe backup', () async {
      final store = ZoolStore();
      await store.loadFromStorage();
      store.registerAccount(
        fullName: 'أحمد إبراهيم',
        email: 'ahmed@example.com',
        phone: '+249900001111',
        password: 'strongpassword',
        countryCode: 'SD',
        cityName: 'بورتسودان',
        acceptedTerms: true,
      );

      // 25. Favorites
      store.toggleFavoriteShop(kShops.first.id);
      store.toggleFavoriteProduct(kShops.first.products.first.id);
      expect(store.isShopFavorite(kShops.first.id), isTrue);
      expect(store.isProductFavorite(kShops.first.products.first.id), isTrue);

      // 24. Notifications
      expect(store.unreadNotificationCount, greaterThan(0));
      store.markAllNotificationsRead();
      expect(store.unreadNotificationCount, 0);

      // 27. Support ticket & city request
      final ticketRes = store.submitSupportTicket(
        subject: 'تأخر طلب',
        message: 'الرجاء المتابعة مع المندوب',
      );
      expect(ticketRes.success, isTrue);
      expect(store.supportTickets.length, 1);

      final cityReq = store.submitCityRequest(
        cityName: 'منطقة جديدة',
        regionName: 'البحر الأحمر',
      );
      expect(cityReq.success, isTrue);
      expect(store.cityRequests.length, 1);

      // Safe backup excludes password hash
      final backupJson = store.exportSafeBackupJson();
      expect(backupJson, isNot(contains('passwordHash')));
      expect(backupJson, contains('ahmed@example.com'));
    });
  });

  group('UpdateService', () {
    test('compares versions and resolves APK asset URL', () {
      expect(UpdateService.isNewerVersion('v0.8.0', '0.7.0'), isTrue);
      expect(UpdateService.isNewerVersion('v0.7.0', '0.7.0'), isFalse);

      final payload = jsonEncode({
        'tag_name': 'v0.8.0',
        'name': 'ZoolFast v0.8.0',
        'body': 'تحديث جديد',
        'html_url': 'https://github.com/example/repo/releases/tag/v0.8.0',
        'assets': [
          {
            'name': 'ZoolFast-v0.8.0.apk',
            'browser_download_url':
                'https://github.com/example/repo/releases/download/v0.8.0/ZoolFast-v0.8.0.apk',
          },
        ],
      });
      final info = UpdateService.parseLatestReleaseJson(
        payload,
        currentVersion: '0.7.0',
      );
      expect(info, isNotNull);
      expect(info!.downloadUrl, endsWith('ZoolFast-v0.8.0.apk'));
    });
  });

  group('Widgets: Watermark removed, Copyright ©, Legal, Auth, Location (Tests 11, 28-30)', () {
    testWidgets('Splash & Home render CopyrightFooter with © and zero watermark',
        (tester) async {
      await tester.pumpWidget(const ZoolFastApp(autoCheckUpdates: false));
      await tester.pump(const Duration(milliseconds: 950));

      // 29. Proper typographic © copyright footer
      expect(find.text('© 2026 ZOOLFAST'), findsOneWidget);
      expect(find.text('جميع الحقوق محفوظة'), findsOneWidget);

      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();

      // 28. Confirm no faint watermark Opacity widget remains
      expect(find.byType(Opacity), findsNothing);
      expect(find.text('تصنيفات المتاجر'), findsOneWidget);
      expect(find.text('المطاعم'), findsOneWidget);
      expect(find.text('المخابز والحلويات'), findsOneWidget);
      expect(find.text('الإلكترونيات'), findsOneWidget);
      expect(find.byType(CopyrightFooter), findsWidgets);
    });

    testWidgets('Terms & Privacy pages display required verbatim content',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TermsPage()));
      expect(find.text(kTermsTitle), findsOneWidget);
      expect(find.text(kTermsIssueDate), findsOneWidget);
      expect(find.text('1. التعريف بالمنصة'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyPage()));
      expect(find.text(kPrivacyTitle), findsOneWidget);
      expect(find.text('1. البيانات التي نجمعها'), findsOneWidget);
    });

    testWidgets('AuthPage registration displays mandatory verbatim consent checkbox',
        (tester) async {
      final store = ZoolStore();
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: AuthPage(store: store, initialRegister: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(kConsentCheckboxText),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(kConsentCheckboxText), findsOneWidget);
      expect(find.text('قراءة الشروط والأحكام'), findsOneWidget);
      expect(find.text('قراءة سياسة الخصوصية'), findsOneWidget);
    });

    testWidgets('LocationPickerPage shows all 6 countries and filters cities',
        (tester) async {
      final store = ZoolStore();
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: LocationPickerPage(store: store),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('السودان'), findsWidgets);
      expect(find.textContaining('الأردن'), findsWidgets);
      expect(find.textContaining('سلطنة عمان'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('بورتسودان'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('بورتسودان'), findsWidgets);
    });
  });
}
