// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Gear Bridge';

  @override
  String get home => 'Home';

  @override
  String get devices => 'Devices';

  @override
  String get mappings => 'Mappings';

  @override
  String get settings => 'Settings';

  @override
  String get controller => 'Controller';

  @override
  String get device => 'Guitar device';

  @override
  String get bridge => 'Bridge';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting…';

  @override
  String get scanning => 'Scanning…';

  @override
  String get ready => 'Ready';

  @override
  String get notReady => 'Not ready';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get scanController => 'Choose MIDI controller';

  @override
  String get scanDevice => 'Choose guitar device';

  @override
  String get noDevices => 'No compatible devices found';

  @override
  String get previousPreset => 'Previous preset';

  @override
  String get nextPreset => 'Next preset';

  @override
  String get toggleDrive => 'Toggle drive';

  @override
  String get toggleDelay => 'Toggle delay';

  @override
  String get toggleModulation => 'Toggle modulation';

  @override
  String get toggleReverb => 'Toggle reverb';

  @override
  String get learn => 'Learn';

  @override
  String get learning => 'Press a controller switch…';

  @override
  String get preset => 'Preset';

  @override
  String get tapToLearn => 'Tap to learn';

  @override
  String get mappingHint => 'Learn a MIDI command for each action.';

  @override
  String get about => 'Universal bridge for MIDI controllers and guitar gear';

  @override
  String get welcome => 'Connect your gear';

  @override
  String get welcomeBody =>
      'Choose your controller and guitar device. Gear Bridge reconnects only to the devices you select.';

  @override
  String get getStarted => 'Get started';

  @override
  String get connectionFailed =>
      'Could not connect. Make sure the device is powered on and not connected elsewhere.';
}
