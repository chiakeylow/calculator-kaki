import '../models/converter_settings.dart';
import 'key_value_store.dart';

abstract interface class SettingsRepository {
  Future<ConverterSettings> load();
  Future<void> save(ConverterSettings settings);
}

class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._store);

  static const _key = 'settings_v1';

  final KeyValueStore _store;

  @override
  Future<ConverterSettings> load() async {
    final json = await _store.read(_key);
    return json == null
        ? const ConverterSettings()
        : ConverterSettings.fromJson(json);
  }

  @override
  Future<void> save(ConverterSettings settings) =>
      _store.write(_key, settings.toJson());
}
