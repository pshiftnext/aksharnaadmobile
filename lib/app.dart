import 'package:akshar_naad/routes/app_pages.dart';
import 'package:akshar_naad/routes/app_routes.dart';
import 'package:akshar_naad/state/player_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/theme/app_theme.dart';

/// App-wide preferences. Kept in memory here; persist with shared_preferences
/// when you add it — only [_load] and the setters need to change.
class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  double _textScale = 1.0;
  bool _gujaratiFirst = true;
  bool _downloadOnWifiOnly = true;

  ThemeMode get themeMode => _themeMode;

  double get textScale => _textScale;

  bool get gujaratiFirst => _gujaratiFirst;

  bool get downloadOnWifiOnly => _downloadOnWifiOnly;

  void setThemeMode(ThemeMode v) {
    _themeMode = v;
    notifyListeners();
  }

  void setTextScale(double v) {
    _textScale = double.parse(v.toStringAsFixed(2));
    notifyListeners();
  }

  void setGujaratiFirst(bool v) {
    _gujaratiFirst = v;
    notifyListeners();
  }

  void setDownloadOnWifiOnly(bool v) {
    _downloadOnWifiOnly = v;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class AksharNaad extends StatefulWidget {
  const AksharNaad({super.key});

  @override
  State<AksharNaad> createState() => _AksharNaadState();
}

class _AksharNaadState extends State<AksharNaad> {
  final _settings = AppSettings();
  final _player = PlayerController();

  @override
  void dispose() {
    _settings.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: _settings,
      child: PlayerScope(
        controller: _player,
        child: AnimatedBuilder(
          animation: _settings,
          builder: (context, _) => GetMaterialApp(
            title: 'Akshar Naad',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _settings.themeMode,
            initialRoute: Routes.splashScreen,
            getPages: AppPages.pages,
            defaultTransition: Transition.fadeIn,
            transitionDuration: const Duration(milliseconds: 500),
          ),
        ),
      ),
    );
  }
}
