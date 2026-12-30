import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// The tilted orange dot from the logo. Marks the currency being edited.
class BrandDot extends StatelessWidget {
  const BrandDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: AppShape.brandDotAngle,
      child: const SizedBox.square(
        dimension: 14,
        child: ColoredBox(color: AppColors.brandOrange),
      ),
    );
  }
}
