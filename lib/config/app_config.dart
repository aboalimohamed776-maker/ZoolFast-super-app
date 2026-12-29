/// Central app metadata used by UI, legal consent, and the GitHub Releases updater.
class AppConfig {
  const AppConfig._();

  static const String appName = 'ZOOLFAST';
  static const String displayName = 'ZoolFast';
  static const String appVersion = '0.7.0';
  static const int buildNumber = 7;
  static const String applicationId = 'com.zoolfast.app';
  static const String supportPhone = '+249 124 058 142';
  static const String supportPhoneDigits = '249124058142';
  static const String supportEmail = 'support@zoolfast.app';
  static const String supportWhatsAppUrl =
      'https://wa.me/$supportPhoneDigits?text=%D9%85%D8%B1%D8%AD%D8%A8%D8%A7%D9%8B%20ZOOLFAST%D8%8C%20%D8%A3%D8%AD%D8%AA%D8%A7%D8%AC%20%D9%85%D8%B3%D8%A7%D8%B9%D8%AF%D8%A9';

  static const String termsVersion = '2026-12-29';
  static const String termsDisplayDate = '29 ديسمبر 2026';

  static const String githubRepo = 'aboalimohamed776-maker/ZoolFast-super-app';
  static const String releasesApiUrl =
      'https://api.github.com/repos/$githubRepo/releases/latest';
  static const String releasesPageUrl =
      'https://github.com/$githubRepo/releases/latest';
}
