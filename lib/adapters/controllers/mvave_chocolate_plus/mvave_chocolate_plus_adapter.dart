import 'dart:async';
import 'package:flutter_midi_command/flutter_midi_command.dart';
import '../../../domain/connection/connection_status.dart';
import '../../../domain/identity/gear_identity.dart';
import '../../../domain/midi/midi_event.dart';
import '../../../ports/controller_port.dart';
import 'chocolate_device_matcher.dart';

final class MvaveChocolatePlusAdapter implements ControllerPort {
  MvaveChocolatePlusAdapter({MidiCommand? midi})
    : _midi = midi ?? MidiCommand();
  final MidiCommand _midi;
  final ChocolateDeviceMatcher _matcher = ChocolateDeviceMatcher();
  final StreamController<MidiEvent> _events =
      StreamController<MidiEvent>.broadcast();
  final StreamController<ConnectionStatus> _states =
      StreamController<ConnectionStatus>.broadcast();
  StreamSubscription<MidiPacket>? _subscription;
  MidiDevice? _connected;
  ConnectionStatus _state = ConnectionStatus.idle;

  void _ensureMidiSubscription() {
    if (_subscription != null) return;
    _subscription = _midi.onMidiDataReceived?.listen(
      (MidiPacket packet) {
        final MidiDevice? connected = _connected;
        if (connected == null || packet.device.id != connected.id) return;
        final MidiEvent? event = parseMidiBytes(packet.data);
        if (event != null) _events.add(event);
      },
      onError: (_) {
        _connected = null;
        _setState(ConnectionStatus.error);
      },
      onDone: () {
        _subscription = null;
        if (_connected != null) {
          _connected = null;
          _setState(ConnectionStatus.disconnected);
        }
      },
    );
  }

  void _setState(ConnectionStatus value) {
    _state = value;
    _states.add(value);
  }

  @override
  ConnectionStatus get connectionState => _state;
  @override
  Stream<MidiEvent> get midiEvents => _events.stream;
  @override
  Stream<ConnectionStatus> get states => _states.stream;

  @override
  Future<List<ControllerIdentity>> scan() async {
    final ConnectionStatus previousState = _state;
    _setState(ConnectionStatus.scanning);
    await _midi.startBluetoothCentral();
    await _midi.waitUntilBluetoothIsInitialized();
    _ensureMidiSubscription();
    await _midi.startScanningForBluetoothDevices();
    await Future<void>.delayed(const Duration(seconds: 3));
    _midi.stopScanningForBluetoothDevices();
    final List<MidiDevice> devices = await _midi.devices ?? <MidiDevice>[];
    _setState(previousState == ConnectionStatus.connected
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected);
    return devices
        .where((MidiDevice d) => _matcher.matches(d.name))
        .map((MidiDevice d) => ControllerIdentity(id: d.id, name: d.name))
        .toList();
  }

  @override
  Future<void> connect(ControllerIdentity identity) async {
    if (_connected?.id == identity.id && _state == ConnectionStatus.connected) {
      return;
    }
    _setState(ConnectionStatus.connecting);
    try {
      await _midi.startBluetoothCentral();
      await _midi.waitUntilBluetoothIsInitialized();
      _ensureMidiSubscription();
      final List<MidiDevice> devices = await _midi.devices ?? <MidiDevice>[];
      final MidiDevice? match = devices
          .where((MidiDevice d) => d.id == identity.id)
          .firstOrNull;
      if (match == null) {
        _connected = null;
        _setState(ConnectionStatus.error);
        return;
      }

      // A platform-cached `connected` flag does not guarantee that this app
      // owns an active MIDI receive session. Reopen it to avoid reporting a
      // Bluetooth link that never delivers controller packets.
      if (match.connected) {
        _midi.disconnectDevice(match);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      await _midi.connectToDevice(match);
      for (int attempt = 0; attempt < 20; attempt++) {
        final List<MidiDevice> refreshed =
            await _midi.devices ?? <MidiDevice>[];
        final MidiDevice? connected = refreshed
            .where(
              (MidiDevice device) =>
                  device.id == identity.id && device.connected,
            )
            .firstOrNull;
        if (connected != null) {
          _connected = connected;
          _ensureMidiSubscription();
          _setState(ConnectionStatus.connected);
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      _connected = null;
      _setState(ConnectionStatus.error);
    } on Object {
      _connected = null;
      _setState(ConnectionStatus.error);
    }
  }

  @override
  Future<void> disconnect() async {
    final MidiDevice? device = _connected;
    if (device != null) _midi.disconnectDevice(device);
    _connected = null;
    _setState(ConnectionStatus.disconnected);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _events.close();
    await _states.close();
  }
}
