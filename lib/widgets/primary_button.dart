import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// The one main button on each page.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(64),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        textStyle: AppText.button.copyWith(fontFamily: 'Baloo 2'),
        shape: const RoundedRectangleBorder(borderRadius: AppShape.radius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 24),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
