import 'package:flutter/material.dart';

import '../../app/design.dart';
import '../../l10n/localization.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final updated = MaterialLocalizations.of(
      context,
    ).formatCompactDate(DateTime(2026, 12, 6));
    return PageList(
      children: [
        Text(strings.brandName),
        Text(
          strings.privacyUpdated(updated),
          style: const TextStyle(color: muted),
        ),
        for (final (title, body) in [
          (strings.privacySection1Title, strings.privacySection1Body),
          (strings.privacySection2Title, strings.privacySection2Body),
          (strings.privacySection3Title, strings.privacySection3Body),
          (strings.privacySection4Title, strings.privacySection4Body),
          (strings.privacySection5Title, strings.privacySection5Body),
        ])
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(title),
                const SizedBox(height: 8),
                SelectableText(body),
              ],
            ),
          ),
        const SelectableText('tranlinh101h@gmail.com'),
      ],
    );
  }
}
