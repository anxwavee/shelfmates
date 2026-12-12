enum AppThemeMode { system, light, dark }

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.onboardingSeen = false,
  });

  final AppThemeMode themeMode;
  final bool onboardingSeen;

  AppSettings copyWith({AppThemeMode? themeMode, bool? onboardingSeen}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    );
  }
}
