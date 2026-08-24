# Universal Gear Bridge

Android-first Flutter bridge between an M-VAVE Chocolate Plus BLE MIDI controller and a Positive Grid Spark GO.

## Architecture

```text
Controller adapter → MidiEvent → ActionMapper → DeviceAction → Device adapter
```

The domain and application layers are pure Dart. MIDI, BLE GATT, and local persistence are isolated behind ports. Both hardware connections are tracked independently; commands flow only while both adapters report `connected`, and writes are serialized.

## Running

```bash
flutter pub get
flutter run
flutter test --coverage
flutter analyze
```

Hardware: Android phone, M-VAVE Chocolate Plus (`FootCtrlPlus`), Positive Grid Spark GO. Grant Nearby Devices/Bluetooth permissions and ensure the Spark app is disconnected from Tone Control.

## Protocol provenance

Spark GO packet construction, UUIDs, handshake, and preset selection were characterized from the public `madv1n/Spark-MIDI-Bridge` v1.2.0 implementation. Effect on/off message shape was characterized against `paulhamsh/SparkMIDI`. Effect model identifiers vary by active preset and still require notification/state parsing and physical hardware validation.

## Adding hardware

Implement `ControllerPort` for another MIDI controller or `DevicePort` for another amp/modeler. Register it in `composition/dependencies.dart`; the bridge, mapper, and domain actions do not change.

## Localization

Add an ARB file beside `lib/presentation/localization/app_en.arb` (for example `app_pt.arb`), translate every key, then run `flutter gen-l10n`.

## Hardware validation still required

- Android runtime permission UX on the target handset.
- Spark GO firmware variants and reconnect behavior.
- Active-preset effect model discovery before effect toggles are relied on live.
- Chocolate Plus event shapes for the user's chosen footswitch configuration.
