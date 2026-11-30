import '../repositories/settings_repository.dart';
import '../settings_keys.dart';

/// Stores the user's own EGP-per-USD rate, or clears it when null.
class SaveUsdRate {
  const SaveUsdRate(this._settings);

  final SettingsRepository _settings;

  Future<void> call(double? egpPerUsd) {
    if (egpPerUsd == null) return _settings.remove(SettingsKeys.usdRate);
    return _settings.write(SettingsKeys.usdRate, '$egpPerUsd');
  }
}
