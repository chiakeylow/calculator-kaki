import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../data/rate_sources.dart';
import '../models/rate_table.dart';

/// Says how fresh the rates are, and credits a source that asks for it.
class RateStatusLine extends StatelessWidget {
  const RateStatusLine({
    required this.table,
    required this.isOffline,
    super.key,
  });

  final RateTable table;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM').format(table.updatedAt);
    final credit = RateCredit.forSource(table.source);
    final style = AppText.small.copyWith(color: AppColors.soft);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Text(
          isOffline ? 'Offline, rates from $date' : 'Rates from $date',
          style: style,
        ),
        if (credit != null)
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => unawaited(
                launchUrl(
                  Uri.parse(credit.url),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  credit.text,
                  style: style.copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
