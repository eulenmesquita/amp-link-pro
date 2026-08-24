import 'package:flutter_test/flutter_test.dart';
import 'package:universal_gear_bridge/adapters/devices/spark_go/spark_device_matcher.dart';
import 'package:universal_gear_bridge/adapters/devices/spark_go/spark_protocol.dart';
import 'package:universal_gear_bridge/domain/device/device_action.dart';

void main() {
  test('Spark GO preset 1 matches working v1.2.0 characterization vector', () {
    final SparkProtocol protocol = SparkProtocol();
    expect(protocol.encode(const SelectPreset(0)), <int>[
      1,
      254,
      0,
      0,
      83,
      254,
      26,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      240,
      1,
      33,
      0,
      1,
      56,
      0,
      0,
      0,
      247,
    ]);
  });
  test('next and previous wrap across four hardware presets', () {
    final SparkProtocol protocol = SparkProtocol();
    protocol.encode(const PreviousPreset());
    expect(protocol.currentPreset, 3);
    protocol.encode(const NextPreset());
    expect(protocol.currentPreset, 0);
  });
  test('effect frames preserve command and boolean serialization', () {
    final SparkProtocol protocol = SparkProtocol(initialSequence: 35);
    protocol.activeEffects[EffectType.drive] = const SparkEffectState(
      name: 'Overdrive',
      enabled: false,
    );
    final List<int> on = protocol.encode(
      const SetEffectEnabled(EffectType.drive, true),
    );
    expect(
      _hex(on),
      '01 FE 00 00 53 FE 26 00 00 00 00 00 00 00 00 00 '
      'F0 01 24 33 01 15 02 09 29 4F 76 65 72 64 10 72 69 76 65 43 00 F7',
    );
    final List<int> off = protocol.encode(
      const SetEffectEnabled(EffectType.drive, false),
    );
    expect(off, isNot(equals(on)));
  });
  test('requests the active preset using the characterized 02/01 command', () {
    final SparkProtocol protocol = SparkProtocol(initialSequence: 34);
    expect(
      _hex(protocol.requestCurrentPreset()),
      '01 FE 00 00 53 FE 1A 00 00 00 00 00 00 00 00 00 '
      'F0 01 23 01 02 01 00 01 00 F7',
    );
  });
  test('matcher rejects Spark Audio and accepts Tone Control', () {
    final SparkDeviceMatcher matcher = SparkDeviceMatcher();
    expect(
      matcher.matches(name: 'Spark GO Audio', serviceUuids: const <String>[]),
      isFalse,
    );
    expect(
      matcher.matches(
        name: 'Spark GO BLE',
        serviceUuids: const <String>[SparkDeviceMatcher.serviceUuid],
      ),
      isTrue,
    );
  });
}

String _hex(List<int> bytes) => bytes
    .map((int byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');
