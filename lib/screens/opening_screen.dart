import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// Shown only while saved rates load, so it is never a wait of its own.
class OpeningScreen extends StatelessWidget {
  const OpeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/kokaki_logo.svg',
              width: 232,
              semanticsLabel: 'Kokaki',
            ),
            const SizedBox(height: 28),
            Text(
              'Your currency kaki',
              style: AppText.body.copyWith(fontSize: 20, color: AppColors.soft),
            ),
          ],
        ),
      ),
    );
  }
}
