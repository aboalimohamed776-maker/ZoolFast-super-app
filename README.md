# ZoolFast — Day 4 Final Super App UI

نسخة Flutter phone-friendly في ملف واحد: `lib/main.dart`.

## الهوية المقفلة

الشعار الرسمي هو علامة Z السوداء مع أربع خطوط سرعة ودبوس موقع صغير على خلفية صفراء `#FFD700`. النسخة الداكنة تعكس الألوان. لا يوجد نص داخل الشعار.

## التشغيل

```bash
flutter pub get
flutter run
```

للـ APK:

```bash
dart run flutter_launcher_icons
flutter build apk --release
```

## شاشات Day 4

Splash متحرك، Home مع اختيار الدولة والعملات الخمس، ست فئات، قائمة المتاجر، صفحة المنتجات، السلة والدفع، الطلبات، الحساب، وبطاقة المؤسس. تستخدم صور المتاجر روابط `picsum.photos` تجريبية مع fallback للشعار.

## الدفع

السودان يعرض تفعيلًا أسبوعيًا عبر بنكك / فوري / أوكاش. الدول الأخرى تعرض محاكاة دفع داخل التطبيق مع ملاحظة عمولة 15%.

## ملاحظة البناء

GitHub Actions يبني APK v0.4 ويرفعه كـ `ZoolFast-v04-APK`. بيئة Sandbox الحالية لا تحتوي Flutter SDK؛ لذلك الفحص النهائي يتم على GitHub Actions.
