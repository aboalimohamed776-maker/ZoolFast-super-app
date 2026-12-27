import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zoolfast/data/mock_data.dart';
import 'package:zoolfast/main.dart';
import 'package:zoolfast/models/models.dart';
import 'package:zoolfast/services/update_service.dart';
import 'package:zoolfast/state/zool_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ZoolStore logic', () {
    test('converts prices and calculates international 15% commission', () {
      final store = ZoolStore();
      final restaurant = kShops.first;
      final item = restaurant.products.first;

      // Sudan default: local activation (0% online commission added)
      store.addProduct(restaurant, item);
      expect(store.cartItemCount, 1);
      expect(store.serviceFeeLocal, 0);
      expect(store.totalLocal, store.subtotalLocal);

      // Switch to Saudi Arabia: 15% commission applies
      final saudi = countryByCode('SA');
      store.selectCountry(saudi);
      expect(store.selectedPaymentMethod.sudanOnly, isFalse);
      expect(store.serviceFeeLocal, greaterThan(0));
      expect(store.totalLocal, store.subtotalLocal + store.serviceFeeLocal);
    });

    test('increments, decrements, persists, checks out, and reorders', () async {
      final store = ZoolStore();
      await store.loadFromStorage();
      final shop = kShops.first;
      final product = shop.products.first;

      store.addProduct(shop, product);
      store.addProduct(shop, product);
      expect(store.quantityOf(product.id), 2);

      store.decrementProductById(product.id);
      expect(store.quantityOf(product.id), 1);

      store.updateDeliveryAddress('بورتسودان - حي المطار');
      final order = store.checkout(referenceNote: 'BK-9988');
      expect(order, isNotNull);
      expect(store.cart, isEmpty);
      expect(store.orders.length, 1);
      expect(order!.status, OrderStatus.received);
      expect(order.paymentMethodLabel, contains('BK-9988'));

      store.advanceOrderStatus(order.id);
      expect(store.orders.first.status, OrderStatus.preparing);
      await store.flushPersistence();

      // Reload into a fresh store instance to verify SharedPreferences persistence
      final reloaded = ZoolStore();
      await reloaded.loadFromStorage();
      expect(reloaded.orders.length, 1);
      expect(reloaded.orders.first.status, OrderStatus.preparing);
      expect(reloaded.deliveryAddress, 'بورتسودان - حي المطار');

      reloaded.reorder(reloaded.orders.first);
      expect(reloaded.cartItemCount, 1);
    });

    test('searches shops by product name and category', () {
      final store = ZoolStore();
      final results = store.searchShops('شية');
      expect(results, isNotEmpty);
      expect(results.first.id, 'blue-nile-restaurant');

      final pharmacyResults = store.searchShops('', categoryId: 'pharmacy');
      expect(pharmacyResults.length, 1);
      expect(pharmacyResults.first.id, 'shifa-pharmacy');
    });
  });

  group('UpdateService', () {
    test('compares semantic versions accurately', () {
      expect(UpdateService.isNewerVersion('v0.7.0', '0.6.0'), isTrue);
      expect(UpdateService.isNewerVersion('0.6.1+7', '0.6.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.0.0', '0.9.9'), isTrue);
      expect(UpdateService.isNewerVersion('v0.6.0', '0.6.0'), isFalse);
      expect(UpdateService.isNewerVersion('0.5.9', '0.6.0'), isFalse);
      expect(UpdateService.isNewerVersion('0.6.0-beta.1', '0.6.0'), isFalse);
    });

    test('parses GitHub Releases payload and picks APK download URL', () {
      final payload = jsonEncode({
        'tag_name': 'v0.7.0',
        'name': 'ZoolFast v0.7.0',
        'body': 'تحسينات جديدة',
        'html_url': 'https://github.com/example/repo/releases/tag/v0.7.0',
        'assets': [
          {
            'name': 'ZoolFast-v0.7.0.apk',
            'browser_download_url':
                'https://github.com/example/repo/releases/download/v0.7.0/ZoolFast-v0.7.0.apk',
          },
        ],
      });

      final info = UpdateService.parseLatestReleaseJson(
        payload,
        currentVersion: '0.6.0',
      );
      expect(info, isNotNull);
      expect(info!.version, '0.7.0');
      expect(info.downloadUrl, endsWith('ZoolFast-v0.7.0.apk'));
      expect(info.notes, 'تحسينات جديدة');

      // Same version should return null (no update available).
      expect(
        UpdateService.parseLatestReleaseJson(payload, currentVersion: '0.7.0'),
        isNull,
      );
    });

    test('falls back to html_url when no APK asset is attached', () {
      final payload = jsonEncode({
        'tag_name': 'v0.8.0',
        'html_url': 'https://github.com/example/repo/releases/tag/v0.8.0',
        'assets': [],
      });

      final info = UpdateService.parseLatestReleaseJson(
        payload,
        currentVersion: '0.6.0',
      );
      expect(info, isNotNull);
      expect(
        info!.downloadUrl,
        'https://github.com/example/repo/releases/tag/v0.8.0',
      );
    });
  });

  group('ZoolFast widgets', () {
    testWidgets('Splash renders and navigates to Home with categories & search',
        (tester) async {
      await tester.pumpWidget(const ZoolFastApp(autoCheckUpdates: false));
      await tester.pump(const Duration(milliseconds: 950));

      expect(find.text('ZoolFast'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsOneWidget);

      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();

      expect(find.text('التصنيفات'), findsOneWidget);
      expect(find.text('مطاعم'), findsOneWidget);
      expect(find.text('سوبرماركت'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets(
        'Account tab shows update checker and country selector switches currency',
        (tester) async {
      final store = ZoolStore();
      await tester.pumpWidget(
        ZoolFastApp(store: store, autoCheckUpdates: false),
      );
      await tester.pump(const Duration(milliseconds: 950));

      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('حسابي'));
      await tester.pumpAndSettle();

      expect(find.text('التحقق من التحديثات'), findsOneWidget);
      expect(find.text('الإصدار الحالي v0.6.0'), findsOneWidget);

      expect(find.text('الدولة والعملة'), findsOneWidget);
      await tester.tap(find.text('الدولة والعملة'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('السعودية'));
      await tester.pumpAndSettle();

      expect(store.country.code, 'SA');
      expect(find.textContaining('SAR'), findsWidgets);
    });
  });
}
