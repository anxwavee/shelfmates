import 'package:shelfmates/core/storage/key_value_store.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';

abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._store);

  final KeyValueStore _store;

  static const themeKey = 'theme_mode';
  static const onboardingKey = 'onboarding_seen';

  @override
  Future<AppSettings> load() async {
    final theme = await _store.getString(themeKey);
    final seen = await _store.getString(onboardingKey);
    return AppSettings(
      themeMode: AppThemeMode.values.asNameMap()[theme] ?? AppThemeMode.system,
      onboardingSeen: seen == 'true',
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _store.setString(themeKey, settings.themeMode.name);
    await _store.setString(onboardingKey, '${settings.onboardingSeen}');
  }
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([AppSettings initial = const AppSettings()])
      : saved = initial;

  AppSettings saved;

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async {
    saved = settings;
  }
}
