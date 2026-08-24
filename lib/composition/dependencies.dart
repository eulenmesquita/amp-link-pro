import '../adapters/controllers/mvave_chocolate_plus/mvave_chocolate_plus_adapter.dart';
import '../adapters/devices/spark_go/spark_go_adapter.dart';
import '../application/bridge/bridge_service.dart';
import '../application/connection/connection_orchestrator.dart';
import '../application/mapping/action_mapper.dart';
import '../infrastructure/persistence/local_store.dart';

final class Dependencies {
  Dependencies._(
    this.controller,
    this.device,
    this.store,
    this.mapper,
    this.bridge,
    this.connections,
  );
  final MvaveChocolatePlusAdapter controller;
  final SparkGoAdapter device;
  final LocalStore store;
  final ActionMapper mapper;
  final BridgeService bridge;
  final ConnectionOrchestrator connections;
  static Future<Dependencies> create() async {
    final LocalStore store = LocalStore();
    final Map<String, String> saved = await store.loadMappings();
    final ActionMapper mapper = ActionMapper(saved.isEmpty ? null : saved);
    final MvaveChocolatePlusAdapter controller = MvaveChocolatePlusAdapter();
    final SparkGoAdapter device = SparkGoAdapter();
    final BridgeService bridge = BridgeService(controller, device, mapper)
      ..start();
    final ConnectionOrchestrator connections = ConnectionOrchestrator(
      controller,
      device,
      store,
    );
    return Dependencies._(
      controller,
      device,
      store,
      mapper,
      bridge,
      connections,
    );
  }
}
