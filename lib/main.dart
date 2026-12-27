import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'screens/splash_page.dart';
import 'state/zool_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZoolFastApp());
}

class ZoolFastApp extends StatefulWidget {
  const ZoolFastApp({
    super.key,
    this.store,
    this.autoCheckUpdates = true,
  });

  final ZoolStore? store;
  final bool autoCheckUpdates;

  @override
  State<ZoolFastApp> createState() => _ZoolFastAppState();
}

class _ZoolFastAppState extends State<ZoolFastApp>
    with SingleTickerProviderStateMixin {
  late final ZoolStore _store;
  late final bool _ownsStore;
  late final AnimationController _intro;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? ZoolStore();
    _store.loadFromStorage();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) => MaterialApp(
        title: 'ZoolFast',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildLightTheme(),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: _started
            ? MainShell(
                store: _store,
                autoCheckUpdates: widget.autoCheckUpdates,
              )
            : SplashPage(
                animation: _intro,
                onStart: () => setState(() => _started = true),
              ),
      ),
    );
  }
}
