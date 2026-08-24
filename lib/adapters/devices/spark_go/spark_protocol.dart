import 'dart:convert';

import '../../../domain/device/device_action.dart';

final class SparkEffectState {
  const SparkEffectState({required this.name, required this.enabled});
  final String name;
  final bool enabled;
}

final class SparkPresetState {
  const SparkPresetState({
    required this.preset,
    required this.name,
    required this.effects,
  });
  final int preset;
  final String name;
  final Map<EffectType, SparkEffectState> effects;
}

final class SparkDecodedMessage {
  const SparkDecodedMessage({
    required this.sequence,
    required this.command,
    required this.subcommand,
    required this.data,
  });
  final int sequence;
  final int command;
  final int subcommand;
  final List<int> data;
}

/// Pure-Dart implementation characterized against spark-midi-tester/protocol.mjs.
final class SparkProtocol {
  SparkProtocol({int initialSequence = 0x20}) : _sequence = initialSequence;
  int _sequence;
  int currentPreset = 0;
  final Map<EffectType, SparkEffectState> activeEffects =
      <EffectType, SparkEffectState>{};

  List<int> encode(DeviceAction action) {
    if (action case SelectPreset(:final preset)) {
      return selectPreset(preset);
    }
    if (action is NextPreset) {
      return selectPreset((currentPreset + 1) % 4);
    }
    if (action is PreviousPreset) {
      return selectPreset((currentPreset + 3) % 4);
    }
    if (action case SetEffectEnabled(:final effect, :final enabled)) {
      return setEffect(effect, enabled);
    }
    if (action case ToggleEffect(:final effect)) {
      final SparkEffectState? state = activeEffects[effect];
      if (state == null) {
        throw StateError(
          'Read the active Spark preset before toggling effects.',
        );
      }
      return setEffect(effect, !state.enabled);
    }
    throw UnsupportedError('Unsupported Spark action: $action');
  }

  List<int> selectPreset(int preset) {
    if (preset < 0 || preset > 3) {
      throw RangeError.range(preset, 0, 3, 'preset');
    }
    currentPreset = preset;
    return buildMessage(0x01, 0x38, <int>[0x00, preset]);
  }

  List<int> requestCurrentPreset({int? hardwarePreset}) {
    if (hardwarePreset != null && (hardwarePreset < 0 || hardwarePreset > 3)) {
      throw RangeError.range(hardwarePreset, 0, 3, 'hardwarePreset');
    }
    return buildMessage(0x02, 0x01, <int>[
      hardwarePreset == null ? 0x01 : 0x00,
      hardwarePreset ?? 0x00,
    ]);
  }

  List<int> setEffect(EffectType effect, bool enabled) {
    final SparkEffectState? state = activeEffects[effect];
    if (state == null) {
      throw StateError('Effect model for ${effect.name} is not available.');
    }
    final List<int> name = utf8.encode(state.name);
    activeEffects[effect] = SparkEffectState(
      name: state.name,
      enabled: enabled,
    );
    return buildMessage(0x01, 0x15, <int>[
      name.length,
      0xa0 + name.length,
      ...name,
      enabled ? 0xc3 : 0xc2,
      0x00,
    ]);
  }

  List<int> buildMessage(int command, int subcommand, List<int> data) {
    _sequence = _sequence >= 127 ? 1 : _sequence + 1;
    final List<int> packed = _toSevenBit(data);
    final int checksum = packed.fold(0, (int value, int byte) => value ^ byte);
    final List<int> chunk = <int>[
      0xf0,
      0x01,
      _sequence,
      checksum,
      command,
      subcommand,
      ...packed,
      0xf7,
    ];
    return <int>[
      0x01,
      0xfe,
      0x00,
      0x00,
      0x53,
      0xfe,
      16 + chunk.length,
      ...List<int>.filled(9, 0),
      ...chunk,
    ];
  }

  SparkDecodedMessage? decodeChunk(List<int> chunk) {
    if (chunk.length < 8 ||
        chunk[0] != 0xf0 ||
        chunk[1] != 0x01 ||
        chunk.last != 0xf7) {
      return null;
    }
    return SparkDecodedMessage(
      sequence: chunk[2],
      command: chunk[4],
      subcommand: chunk[5],
      data: _unpackSevenBit(chunk.sublist(6, chunk.length - 1)),
    );
  }

  int? applyHardwarePresetChange(SparkDecodedMessage message) {
    if (message.command != 0x03 ||
        (message.subcommand != 0x10 && message.subcommand != 0x38) ||
        message.data.length < 2) {
      return null;
    }
    final int preset = message.data[1];
    if (preset < 0 || preset > 3) {
      return null;
    }
    currentPreset = preset;
    return preset;
  }

  SparkPresetState? parsePreset(List<int> data) {
    try {
      final _Cursor cursor = _Cursor(data)..skip(1);
      final int preset = cursor.byte();
      cursor.string();
      final String presetName = cursor.string();
      for (int index = 0; index < 3; index++) {
        cursor.string();
      }
      cursor.skip(5);
      final List<SparkEffectState> pedals = <SparkEffectState>[];
      for (int index = 0; index < 7; index++) {
        final String name = cursor.string();
        final bool enabled = cursor.byte() == 0xc3;
        final int parameterCount = cursor.byte() - 0x90;
        cursor.skip(parameterCount * 7);
        pedals.add(SparkEffectState(name: name, enabled: enabled));
      }
      final SparkPresetState state = SparkPresetState(
        preset: preset,
        name: presetName,
        effects: <EffectType, SparkEffectState>{
          EffectType.drive: pedals[2],
          EffectType.modulation: pedals[4],
          EffectType.delay: pedals[5],
          EffectType.reverb: pedals[6],
        },
      );
      currentPreset = preset;
      activeEffects
        ..clear()
        ..addAll(state.effects);
      return state;
    } on Object {
      return null;
    }
  }

  static List<int> _toSevenBit(List<int> bytes) {
    final List<int> result = <int>[];
    for (int offset = 0; offset < bytes.length; offset += 7) {
      final List<int> group = bytes.sublist(
        offset,
        (offset + 7).clamp(0, bytes.length),
      );
      int highBits = 0;
      for (int index = 0; index < group.length; index++) {
        if ((group[index] & 0x80) != 0) {
          highBits |= 1 << index;
        }
      }
      result.add(highBits);
      result.addAll(group.map((int byte) => byte & 0x7f));
    }
    return result;
  }

  static List<int> _unpackSevenBit(List<int> bytes) {
    final List<int> result = <int>[];
    int offset = 0;
    while (offset < bytes.length) {
      final int highBits = bytes[offset++];
      for (int bit = 0; bit < 7 && offset < bytes.length; bit++) {
        result.add(bytes[offset++] | (((highBits >> bit) & 1) << 7));
      }
    }
    return result;
  }
}

final class _Cursor {
  _Cursor(this.data);
  final List<int> data;
  int position = 0;
  void skip(int count) => position += count;
  int byte() => data[position++];
  String string() {
    int prefix = byte();
    late int length;
    if (prefix == 0xd9) {
      length = byte();
    } else if (prefix >= 0xa0) {
      length = prefix - 0xa0;
    } else {
      prefix = byte();
      length = prefix - 0xa0;
    }
    final String value = utf8.decode(data.sublist(position, position + length));
    position += length;
    return value;
  }
}
