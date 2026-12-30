import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/currency.dart';

/// One line in a list of currencies to choose from.
class CurrencyTile extends StatelessWidget {
  const CurrencyTile({
    required this.currency,
    required this.isSelected,
    required this.onTap,
    this.showAdd = false,
    super.key,
  });

  final Currency currency;
  final bool isSelected;
  final bool showAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppShape.radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppShape.gutter),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: Text(currency.code, style: AppText.listCode),
                ),
                Expanded(
                  child: Text(
                    currency.name,
                    style: AppText.body.copyWith(color: AppColors.soft),
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: AppColors.accent)
                else if (showAdd)
                  const Icon(Icons.add, color: AppColors.brandOrange),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
