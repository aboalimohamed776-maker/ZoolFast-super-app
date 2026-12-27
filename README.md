# ZoolFast — v0.6 Super App UI

تطبيق Flutter بهوية ZoolFast المقفلة وهيكلة منظمة متعددة الملفات تحت مجلد `lib/`.

## الهوية المقفلة والأيقونة الاحترافية

الشعار الرسمي هو علامة **Z** هندسية ديناميكية باللون الأسود مع **أربع خطوط سرعة** ودبوس موقع أحمر صغير (`#D62828`) على خلفية صفراء `#FFD700`، بدون أي نص داخل الشعار.

الأيقونات بدقة 1024×1024 وموسّطة هندسياً:
- `assets/logo.png`: النسخة الأساسية الفاتحة
- `assets/logo_dark.png`: النسخة الداكنة (مطابقة هندسياً)
- `assets/logo_foreground.png`: طبقة شفافة لأيقونات Android التكيفية (`adaptive_icon_foreground`)

## هيكلة المشروع

```text
lib/
  main.dart                    # نقطة الدخول وتهيئة RTL والثيم
  config/app_config.dart       # بيانات الإصدار ومعرّف الحزمة وروابط GitHub Releases
  services/update_service.dart # فاحص التحديثات التلقائي عبر GitHub Releases
  theme/app_theme.dart         # الألوان المعتمدة وإعدادات Material 3
  models/models.dart           # النماذج (الدولة، التصنيف، المتجر، المنتج، السلة، الطلب)
  data/mock_data.dart          # بيانات واقعية متعددة الدول والتصنيفات والمتاجر
  state/zool_store.dart        # إدارة الحالة + الحفظ المحلي عبر SharedPreferences
  widgets/                     # مكونات الهوية ونافذة توفر التحديث
  screens/                     # شاشات التطبيق
```

## أبرز المزايا والتحسينات

- بحث فوري عن المتاجر والمنتجات من الشاشة الرئيسية وداخل كل تصنيف.
- تحويل الأسعار تلقائياً حسب الدولة والعملة المختارة (`SDG`, `SAR`, `EGP`, `AED`, `QAR`).
- سلة تسوق كاملة مع تعديل الكمية (`+`/`-`)، عدّاد حي في شريط التنقل، وإدخال عنوان التوصيل.
- مسار دفع متكامل:
  - **السودان:** تفعيل أسبوعي عبر **بنكك / فوري / أوكاش** مع حقل اختياري لرقم المرجع.
  - **الدول الأخرى:** بطاقة بنكية أو محفظة رقمية مع حساب واضح لعمولة التشغيل **15%**.
- سجل طلبات محفوظ محلياً مع حالات الطلب وإمكانية **إعادة الطلب**.
- فحص تلقائي ويدوي للتحديثات عبر **GitHub Releases** (مع زر **تحميل** وزر **نسخ الرابط**).
- إصلاح إضافة صلاحية `INTERNET` في نسخة **Release** وإعداد `<queries>` لفتح روابط `https`.
- تثبيت معرّف الحزمة الدائم: `com.zoolfast.app`.

## إعداد مفتاح التوقيع الدائم (للتحديث المباشر فوق النسخة المثبّتة)

لكي يتمكّن المستخدمون من تثبيت أي تحديث مستقبلي فوق النسخة الحالية **بدون حذف التطبيق وبدون فقدان بياناتهم**، يجب إضافة مفتاح توقيع دائم (Keystore) في **GitHub Secrets** مرة واحدة فقط:

### 1. إنشاء المفتاح على جهازك
```bash
keytool -genkey -v -keystore zoolfast-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias zoolfast
```
> **مهم جداً:** احتفظ بنسخة احتياطية آمنة من ملف `zoolfast-release.jks` وكلمات المرور خارج GitHub، ولا ترفع الملف أبداً إلى المستودع.

### 2. تحويل الملف إلى Base64
- **Linux / macOS:**
  ```bash
  base64 -w0 zoolfast-release.jks
  ```
- **Windows (PowerShell):**
  ```powershell
  [Convert]::ToBase64String([IO.File]::ReadAllBytes("zoolfast-release.jks"))
  ```

### 3. إضافة الأسرار في GitHub
من داخل المستودع: **Settings → Secrets and variables → Actions → New repository secret**، أضف الأسرار الأربعة التالية:

| الاسم | القيمة |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | ناتج أمر Base64 في الخطوة السابقة |
| `ANDROID_KEYSTORE_PASSWORD` | كلمة مرور ملف Keystore |
| `ANDROID_KEY_ALIAS` | `zoolfast` (أو الـ alias الذي اخترته) |
| `ANDROID_KEY_PASSWORD` | كلمة مرور المفتاح |

*(إذا لم تُضَف الأسرار بعد، يواصل البناء عمله بمفتاح Debug مؤقت مع إظهار تحذير في سجل GitHub Actions.)*

## إصدار نسخة جديدة مستقبلاً

1. ارفع رقم الإصدار والبناء في كل من `pubspec.yaml` (`version: 0.7.0+7`) و`lib/config/app_config.dart` (`appVersion = '0.7.0'`, `buildNumber = 7`).
2. ادمج التغييرات في `main`.
3. ادفع وسماً جديداً:
   ```bash
   git tag v0.7.0
   git push origin v0.7.0
   ```
   سيقوم GitHub Actions تلقائياً بالتحليل، والاختبار، والتوقيع، وبناء APK، ونشر **GitHub Release** مباشرةً.

## التشغيل والفحص محلياً

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
