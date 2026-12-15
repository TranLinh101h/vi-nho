import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

const maxWalletNameLength = 60;

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

Locale walletLocale(String? code) => Locale(code == 'en' ? 'en' : 'vi');

AppLocalizations walletStrings(String? code) =>
    lookupAppLocalizations(walletLocale(code));

String walletName(String? customName, AppLocalizations strings) {
  final name = customName?.trim();
  return name == null || name.isEmpty ? strings.brandName : name;
}
