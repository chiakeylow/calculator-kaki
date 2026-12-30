import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/key_value_store.dart';
import 'data/rate_repository.dart';
import 'data/settings_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Baloo 2'], text);
  });

  final store = PreferencesStore();
  runApp(
    CurrencyApp(
      rates: RemoteRateRepository(client: http.Client(), store: store),
      settings: LocalSettingsRepository(store),
    ),
  );
}
