import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

import '../../core/database/hive_database.dart';
import '../../shared/models/app_theme_config.dart';
import '../../shared/ugrow_design.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._database);

  final HiveDatabase _database;

  AppThemeConfig _config = const AppThemeConfig();
  Color _seedColor = UGrowColors.lime;
  Color _accentColor = UGrowColors.cyan;

  AppThemeConfig get config => _config;
  Color get seedColor => _seedColor;
  Color get accentColor => _accentColor;

  ThemeData get themeData {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: _seedColor,
      secondary: _accentColor,
      surface: UGrowColors.ink,
      onSurface: Colors.white,
      surfaceContainerHighest: UGrowColors.panel,
      outline: UGrowColors.border,
      outlineVariant: UGrowColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: UGrowColors.black,
      fontFamily: 'Arial',
      textTheme: Typography.whiteMountainView.copyWith(
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
          color: Colors.white,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
          color: Colors.white,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          height: 1.3,
          color: UGrowColors.muted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: UGrowColors.ink,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      cardTheme: const CardThemeData(
        color: UGrowColors.panel,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: UGrowColors.panel,
        labelStyle: TextStyle(color: UGrowColors.muted),
        hintStyle: TextStyle(color: UGrowColors.muted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: UGrowColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: UGrowColors.lime, width: 2),
        ),
      ),
    );
  }

  Future<void> load() async {
    final stored = _database.settings.get(AppThemeConfig.storageKey);
    if (stored is Map) {
      _config = AppThemeConfig.fromJson(stored);
    }
    _seedColor = Color(
      _database.settings.get(
        'themeSeedColor',
        defaultValue: _colorToInt(_seedColor),
      ) as int,
    );
    _accentColor = Color(
      _database.settings.get(
        'themeAccentColor',
        defaultValue: _colorToInt(_accentColor),
      ) as int,
    );
    notifyListeners();
  }

  Future<void> updateFromAssetPath(String assetPath) async {
    await updateFromImageProvider(
      AssetImage(assetPath),
      config: AppThemeConfig(
        backgroundImage: assetPath,
        backgroundImageKind: BackgroundImageKind.asset,
        animationEffectIndex: _config.animationEffectIndex,
        animationGraphicOverride: _config.animationGraphicOverride,
      ),
    );
  }

  Future<void> updateFromNetworkUrl(String url) async {
    await updateFromImageProvider(
      NetworkImage(url),
      config: AppThemeConfig(
        backgroundImage: url,
        backgroundImageKind: BackgroundImageKind.network,
        animationEffectIndex: _config.animationEffectIndex,
        animationGraphicOverride: _config.animationGraphicOverride,
      ),
    );
  }

  Future<void> updateFromImageProvider(
    ImageProvider imageProvider, {
    AppThemeConfig? config,
  }) async {
    final palette = await PaletteGenerator.fromImageProvider(
      imageProvider,
      maximumColorCount: 18,
    );

    _seedColor = palette.vibrantColor?.color ??
        palette.dominantColor?.color ??
        _seedColor;
    _accentColor = palette.lightVibrantColor?.color ??
        palette.darkVibrantColor?.color ??
        _accentColor;
    await _database.settings.put('themeSeedColor', _colorToInt(_seedColor));
    await _database.settings.put('themeAccentColor', _colorToInt(_accentColor));
    if (config != null) {
      _config = config;
      await _database.settings.put(AppThemeConfig.storageKey, _config.toJson());
    }
    notifyListeners();
  }

  Future<void> updateAnimationConfig({
    required int effectIndex,
    String? graphicOverride,
  }) async {
    _config = AppThemeConfig(
      backgroundImage: _config.backgroundImage,
      backgroundImageKind: _config.backgroundImageKind,
      animationEffectIndex: effectIndex.clamp(0, 11),
      animationGraphicOverride: graphicOverride,
    );
    await _database.settings.put(AppThemeConfig.storageKey, _config.toJson());
    notifyListeners();
  }

  int _colorToInt(Color color) {
    return ((color.a * 255).round() << 24) |
        ((color.r * 255).round() << 16) |
        ((color.g * 255).round() << 8) |
        (color.b * 255).round();
  }
}
