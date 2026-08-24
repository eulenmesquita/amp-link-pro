import '../../domain/device/device_action.dart';
import '../../domain/midi/midi_event.dart';

final class ActionMapper {
  ActionMapper([Map<String, String>? mappings])
    : _mappings =
          mappings ??
          <String, String>{
            'cc:0:20': const PreviousPreset().key,
            'cc:0:21': const NextPreset().key,
            'cc:0:22': const ToggleEffect(EffectType.drive).key,
            'cc:0:23': const ToggleEffect(EffectType.delay).key,
          };
  final Map<String, String> _mappings;
  Map<String, String> get mappings => Map.unmodifiable(_mappings);

  DeviceAction? map(MidiEvent event) =>
      actionFromKey(_mappings[event.signature]);
  void learn(MidiEvent event, DeviceAction action) {
    _mappings.removeWhere((String _, String value) => value == action.key);
    _mappings[event.signature] = action.key;
  }

  static DeviceAction? actionFromKey(String? key) => switch (key) {
    'selectPreset:0' => const SelectPreset(0),
    'selectPreset:1' => const SelectPreset(1),
    'selectPreset:2' => const SelectPreset(2),
    'selectPreset:3' => const SelectPreset(3),
    'nextPreset' => const NextPreset(),
    'previousPreset' => const PreviousPreset(),
    'toggle:drive' => const ToggleEffect(EffectType.drive),
    'toggle:delay' => const ToggleEffect(EffectType.delay),
    'toggle:modulation' => const ToggleEffect(EffectType.modulation),
    'toggle:reverb' => const ToggleEffect(EffectType.reverb),
    _ => null,
  };
}
