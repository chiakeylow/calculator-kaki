import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../widgets/primary_button.dart';

/// Shown only when the app has never had any rates to save.
class UnavailableScreen extends StatelessWidget {
  const UnavailableScreen({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppShape.gutter),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const Text(
                          'Connect once to get rates',
                          textAlign: TextAlign.center,
                          style: AppText.code,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'After that, the app also works offline.',
                          textAlign: TextAlign.center,
                          style: AppText.body.copyWith(color: AppColors.soft),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(label: 'Try again', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
