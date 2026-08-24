enum EffectType { drive, delay, modulation, reverb }

sealed class DeviceAction {
  const DeviceAction();
  String get key;
}

final class NextPreset extends DeviceAction {
  const NextPreset();
  @override
  String get key => 'nextPreset';
}

final class PreviousPreset extends DeviceAction {
  const PreviousPreset();
  @override
  String get key => 'previousPreset';
}

final class SelectPreset extends DeviceAction {
  const SelectPreset(this.preset);
  final int preset;
  @override
  String get key => 'selectPreset:$preset';
}

final class ToggleEffect extends DeviceAction {
  const ToggleEffect(this.effect);
  final EffectType effect;
  @override
  String get key => 'toggle:${effect.name}';
}

final class SetEffectEnabled extends DeviceAction {
  const SetEffectEnabled(this.effect, this.enabled);
  final EffectType effect;
  final bool enabled;
  @override
  String get key => 'set:${effect.name}:$enabled';
}
