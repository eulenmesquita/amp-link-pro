sealed class MidiEvent {
  const MidiEvent(this.channel);
  final int channel;
  String get signature;
}

final class MidiControlChange extends MidiEvent {
  const MidiControlChange({
    required int channel,
    required this.controller,
    required this.value,
  }) : super(channel);
  final int controller;
  final int value;
  @override
  String get signature => 'cc:$channel:$controller';
}

final class MidiProgramChange extends MidiEvent {
  const MidiProgramChange({required int channel, required this.program})
    : super(channel);
  final int program;
  @override
  String get signature => 'pc:$channel:$program';
}

final class MidiNoteOn extends MidiEvent {
  const MidiNoteOn({
    required int channel,
    required this.note,
    required this.velocity,
  }) : super(channel);
  final int note;
  final int velocity;
  @override
  String get signature => 'on:$channel:$note';
}

final class MidiNoteOff extends MidiEvent {
  const MidiNoteOff({
    required int channel,
    required this.note,
    required this.velocity,
  }) : super(channel);
  final int note;
  final int velocity;
  @override
  String get signature => 'off:$channel:$note';
}

MidiEvent? parseMidiBytes(List<int> bytes) {
  if (bytes.length < 2) return null;
  final int status = bytes[0];
  final int channel = status & 0x0f;
  final int type = status & 0xf0;
  if (type == 0xc0) {
    return MidiProgramChange(channel: channel, program: bytes[1]);
  }
  if (bytes.length < 3) return null;
  return switch (type) {
    0xb0 => MidiControlChange(
      channel: channel,
      controller: bytes[1],
      value: bytes[2],
    ),
    0x90 when bytes[2] > 0 => MidiNoteOn(
      channel: channel,
      note: bytes[1],
      velocity: bytes[2],
    ),
    0x80 ||
    0x90 => MidiNoteOff(channel: channel, note: bytes[1], velocity: bytes[2]),
    _ => null,
  };
}
