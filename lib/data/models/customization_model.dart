class CustomizationModel {
  // Appearance
  final double glassOpacity;
  final double blurIntensity;
  final double cornerRadius;
  final double borderIntensity;

  // Typography
  final String globalFontCategory;
  final double callerNameFontSize;
  final int callerNameFontWeight;
  final int callerNameColorValue;
  final double letterSpacing;

  // Call Screen Studio
  final String? globalWallpaperPath;
  final double wallpaperDarkening; // 0.0 to 0.8
  final double wallpaperBlur;      // 0.0 to 20.0
  final String avatarShape;        // 'circle', 'square', 'full'
  final bool swipeToAnswer;
  final bool enableHaptics;
  final bool showKeypadLetters;

  const CustomizationModel({
    this.glassOpacity = 0.55,
    this.blurIntensity = 16.0,
    this.cornerRadius = 20.0,
    this.borderIntensity = 0.12,
    this.globalFontCategory = 'nothingDotMatrix',
    this.callerNameFontSize = 32.0,
    this.callerNameFontWeight = 600,
    this.callerNameColorValue = 0xFFFFFFFF,
    this.letterSpacing = 1.5,
    this.globalWallpaperPath,
    this.wallpaperDarkening = 0.35,
    this.wallpaperBlur = 4.0,
    this.avatarShape = 'circle',
    this.swipeToAnswer = true,
    this.enableHaptics = true,
    this.showKeypadLetters = true,
  });

  CustomizationModel copyWith({
    double? glassOpacity,
    double? blurIntensity,
    double? cornerRadius,
    double? borderIntensity,
    String? globalFontCategory,
    double? callerNameFontSize,
    int? callerNameFontWeight,
    int? callerNameColorValue,
    double? letterSpacing,
    String? globalWallpaperPath,
    double? wallpaperDarkening,
    double? wallpaperBlur,
    String? avatarShape,
    bool? swipeToAnswer,
    bool? enableHaptics,
    bool? showKeypadLetters,
  }) {
    return CustomizationModel(
      glassOpacity: glassOpacity ?? this.glassOpacity,
      blurIntensity: blurIntensity ?? this.blurIntensity,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      borderIntensity: borderIntensity ?? this.borderIntensity,
      globalFontCategory: globalFontCategory ?? this.globalFontCategory,
      callerNameFontSize: callerNameFontSize ?? this.callerNameFontSize,
      callerNameFontWeight: callerNameFontWeight ?? this.callerNameFontWeight,
      callerNameColorValue: callerNameColorValue ?? this.callerNameColorValue,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      globalWallpaperPath: globalWallpaperPath ?? this.globalWallpaperPath,
      wallpaperDarkening: wallpaperDarkening ?? this.wallpaperDarkening,
      wallpaperBlur: wallpaperBlur ?? this.wallpaperBlur,
      avatarShape: avatarShape ?? this.avatarShape,
      swipeToAnswer: swipeToAnswer ?? this.swipeToAnswer,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      showKeypadLetters: showKeypadLetters ?? this.showKeypadLetters,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'glassOpacity': glassOpacity,
      'blurIntensity': blurIntensity,
      'cornerRadius': cornerRadius,
      'borderIntensity': borderIntensity,
      'globalFontCategory': globalFontCategory,
      'callerNameFontSize': callerNameFontSize,
      'callerNameFontWeight': callerNameFontWeight,
      'callerNameColorValue': callerNameColorValue,
      'letterSpacing': letterSpacing,
      'globalWallpaperPath': globalWallpaperPath,
      'wallpaperDarkening': wallpaperDarkening,
      'wallpaperBlur': wallpaperBlur,
      'avatarShape': avatarShape,
      'swipeToAnswer': swipeToAnswer ? 1 : 0,
      'enableHaptics': enableHaptics ? 1 : 0,
      'showKeypadLetters': showKeypadLetters ? 1 : 0,
    };
  }

  factory CustomizationModel.fromMap(Map<String, dynamic> map) {
    return CustomizationModel(
      glassOpacity: (map['glassOpacity'] as num?)?.toDouble() ?? 0.55,
      blurIntensity: (map['blurIntensity'] as num?)?.toDouble() ?? 16.0,
      cornerRadius: (map['cornerRadius'] as num?)?.toDouble() ?? 20.0,
      borderIntensity: (map['borderIntensity'] as num?)?.toDouble() ?? 0.12,
      globalFontCategory: map['globalFontCategory'] as String? ?? 'nothingDotMatrix',
      callerNameFontSize: (map['callerNameFontSize'] as num?)?.toDouble() ?? 32.0,
      callerNameFontWeight: map['callerNameFontWeight'] as int? ?? 600,
      callerNameColorValue: map['callerNameColorValue'] as int? ?? 0xFFFFFFFF,
      letterSpacing: (map['letterSpacing'] as num?)?.toDouble() ?? 1.5,
      globalWallpaperPath: map['globalWallpaperPath'] as String?,
      wallpaperDarkening: (map['wallpaperDarkening'] as num?)?.toDouble() ?? 0.35,
      wallpaperBlur: (map['wallpaperBlur'] as num?)?.toDouble() ?? 4.0,
      avatarShape: map['avatarShape'] as String? ?? 'circle',
      swipeToAnswer: (map['swipeToAnswer'] as int? ?? 1) == 1,
      enableHaptics: (map['enableHaptics'] as int? ?? 1) == 1,
      showKeypadLetters: (map['showKeypadLetters'] as int? ?? 1) == 1,
    );
  }
}
