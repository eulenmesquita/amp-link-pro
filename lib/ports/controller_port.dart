import '../domain/connection/connection_status.dart';
import '../domain/identity/gear_identity.dart';
import '../domain/midi/midi_event.dart';

abstract interface class ControllerPort {
  Stream<ConnectionStatus> get states;
  Stream<MidiEvent> get midiEvents;
  ConnectionStatus get connectionState;
  Future<List<ControllerIdentity>> scan();
  Future<void> connect(ControllerIdentity identity);
  Future<void> disconnect();
}
