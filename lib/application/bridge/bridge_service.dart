import 'dart:async';
import '../../domain/connection/connection_status.dart';
import '../../domain/device/device_action.dart';
import '../../domain/midi/midi_event.dart';
import '../../ports/controller_port.dart';
import '../../ports/device_port.dart';
import '../mapping/action_mapper.dart';

final class BridgeService {
  BridgeService(this._controller, this._device, this.mapper);
  final ControllerPort _controller;
  final DevicePort _device;
  final ActionMapper mapper;
  StreamSubscription<MidiEvent>? _midiSubscription;
  Future<void> _queue = Future<void>.value();
  final StreamController<MidiLearnResult> _learnResults =
      StreamController<MidiLearnResult>.broadcast();
  DeviceAction? learningAction;

  Stream<MidiLearnResult> get learnResults => _learnResults.stream;

  BridgeStatus get status =>
      _controller.connectionState == ConnectionStatus.connected &&
          _device.connectionState == ConnectionStatus.connected
      ? BridgeStatus.ready
      : BridgeStatus.notReady;

  void start() {
    _midiSubscription ??= _controller.midiEvents.listen(_handle);
  }

  void beginLearning(DeviceAction action) => learningAction = action;

  void _handle(MidiEvent event) {
    final DeviceAction? learning = learningAction;
    if (learning != null) {
      mapper.learn(event, learning);
      learningAction = null;
      _learnResults.add(MidiLearnResult(event: event, action: learning));
      return;
    }
    if (status != BridgeStatus.ready) return;
    final DeviceAction? action = mapper.map(event);
    if (action == null) return;
    _queue = _queue.then((_) async {
      try {
        await _device.execute(action);
      } on Object {
        // A failed hardware command must not poison the ordered command queue.
      }
    });
  }

  Future<void> dispose() async {
    await _midiSubscription?.cancel();
    await _learnResults.close();
  }
}

final class MidiLearnResult {
  const MidiLearnResult({required this.event, required this.action});
  final MidiEvent event;
  final DeviceAction action;
}
