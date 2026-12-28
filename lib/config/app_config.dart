/// Central app metadata used by UI and the GitHub Releases updater.
class AppConfig {
  const AppConfig._();

  static const String appName = 'ZoolFast';
  static const String appVersion = '0.6.0';
  static const int buildNumber = 6;
  static const String applicationId = 'com.zoolfast.app';

  static const String githubRepo = 'aboalimohamed776-maker/ZoolFast-super-app';
  static const String releasesApiUrl =
      'https://api.github.com/repos/$githubRepo/releases/latest';
  static const String releasesPageUrl =
      'https://github.com/$githubRepo/releases/latest';
}
