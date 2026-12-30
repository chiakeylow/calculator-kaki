import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'data/rate_repository.dart';
import 'data/settings_repository.dart';
import 'screens/converter_screen.dart';
import 'screens/opening_screen.dart';
import 'screens/unavailable_screen.dart';
import 'view_models/converter_view_model.dart';

class CurrencyApp extends StatefulWidget {
  const CurrencyApp({required this.rates, required this.settings, super.key});

  final RateRepository rates;
  final SettingsRepository settings;

  @override
  State<CurrencyApp> createState() => _CurrencyAppState();
}

class _CurrencyAppState extends State<CurrencyApp> {
  late final ConverterViewModel _viewModel;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _viewModel = ConverterViewModel(
      rates: widget.rates,
      settings: widget.settings,
    );
    // Look for newer rates each time the person comes back to the app.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_viewModel.refresh()),
    );
    unawaited(_viewModel.open());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kokaki Currency',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: const Color(0x00000000),
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => switch (_viewModel.status) {
            ConverterStatus.opening => const OpeningScreen(),
            ConverterStatus.unavailable => UnavailableScreen(
                onRetry: () => unawaited(_viewModel.retry()),
              ),
            ConverterStatus.ready => ConverterScreen(
                viewModel: _viewModel,
                rates: widget.rates,
              ),
          },
        ),
      ),
    );
  }
}
