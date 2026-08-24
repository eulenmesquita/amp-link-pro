import 'package:flutter/material.dart';

import 'app_model.dart';
import 'localization/app_localizations.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';

final class GearBridgeApp extends StatelessWidget {
  const GearBridgeApp({required this.model, super.key});
  final AppModel model;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.dark(),
    home: RootScreen(model: model),
  );
}
