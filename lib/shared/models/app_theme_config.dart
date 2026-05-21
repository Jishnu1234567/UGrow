class AppThemeConfig {
  const AppThemeConfig({
    this.backgroundImage,
    this.backgroundImageKind = BackgroundImageKind.none,
    this.animationEffectIndex = 0,
    this.animationGraphicOverride,
  });

  final String? backgroundImage;
  final BackgroundImageKind backgroundImageKind;
  final int animationEffectIndex;
  final String? animationGraphicOverride;

  static const storageKey = 'themeConfig';

  Map<String, dynamic> toJson() {
    return {
      'backgroundImage': backgroundImage,
      'backgroundImageKind': backgroundImageKind.name,
      'animationEffectIndex': animationEffectIndex,
      'animationGraphicOverride': animationGraphicOverride,
    };
  }

  factory AppThemeConfig.fromJson(Map<dynamic, dynamic> json) {
    return AppThemeConfig(
      backgroundImage: json['backgroundImage'] as String?,
      backgroundImageKind: BackgroundImageKind.values.firstWhere(
        (value) => value.name == json['backgroundImageKind'],
        orElse: () => BackgroundImageKind.none,
      ),
      animationEffectIndex:
          (json['animationEffectIndex'] as num?)?.round() ?? 0,
      animationGraphicOverride: json['animationGraphicOverride'] as String?,
    );
  }
}

enum BackgroundImageKind { none, asset, network }
