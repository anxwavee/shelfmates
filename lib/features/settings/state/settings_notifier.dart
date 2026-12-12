import 'package:flutter/foundation.dart';
import 'package:shelfmates/features/settings/data/settings_repository.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._repository);

  final SettingsRepository _repository;

  AppSettings settings = const AppSettings();

  Future<void> load() async {
    settings = await _repository.load();
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    settings = settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.save(settings);
  }

  Future<void> completeOnboarding() async {
    settings = settings.copyWith(onboardingSeen: true);
    notifyListeners();
    await _repository.save(settings);
  }
}
