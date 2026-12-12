import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/core/storage/key_value_store.dart';
import 'package:shelfmates/features/settings/data/settings_repository.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';

void main() {
  test('the theme survives a restart (saved in prefs)', () async {
    final store = MemoryStore();
    final first = SettingsNotifier(PrefsSettingsRepository(store));
    await first.load();
    await first.setThemeMode(AppThemeMode.dark);

    final afterRestart = SettingsNotifier(PrefsSettingsRepository(store));
    await afterRestart.load();
    expect(afterRestart.settings.themeMode, AppThemeMode.dark);
  });

  test('onboarding is shown once', () async {
    final repo = FakeSettingsRepository();
    final settings = SettingsNotifier(repo);
    await settings.load();
    expect(settings.settings.onboardingSeen, isFalse);

    await settings.completeOnboarding();
    expect(repo.saved.onboardingSeen, isTrue);
  });

  test('an unknown stored theme falls back to system', () async {
    final store = MemoryStore({PrefsSettingsRepository.themeKey: 'purple'});
    final settings = SettingsNotifier(PrefsSettingsRepository(store));
    await settings.load();
    expect(settings.settings.themeMode, AppThemeMode.system);
  });
}
