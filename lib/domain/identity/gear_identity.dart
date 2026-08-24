sealed class GearIdentity {
  const GearIdentity({required this.id, required this.name});
  final String id;
  final String name;

  Map<String, String> toJson() => <String, String>{'id': id, 'name': name};
}

final class ControllerIdentity extends GearIdentity {
  const ControllerIdentity({required super.id, required super.name});
  factory ControllerIdentity.fromJson(Map<String, Object?> json) =>
      ControllerIdentity(
        id: json['id']! as String,
        name: json['name']! as String,
      );
}

final class DeviceIdentity extends GearIdentity {
  const DeviceIdentity({required super.id, required super.name});
  factory DeviceIdentity.fromJson(Map<String, Object?> json) =>
      DeviceIdentity(id: json['id']! as String, name: json['name']! as String);
}
