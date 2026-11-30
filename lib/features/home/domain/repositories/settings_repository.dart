/// Small key/value store for the settings the user owns, like the USD rate.
abstract interface class SettingsRepository {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> remove(String key);
}
