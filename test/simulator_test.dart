import 'package:fieldlog/core/network/network_simulator.dart';
import 'package:fieldlog/features/visits/data/services/sync.dart';
import 'package:fieldlog/features/visits/domain/entities/visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'disconnect during upload prevents acknowledgement even after reconnect',
    (tester) async {
      final network = NetworkSimulator();
      final api = FakeApi(network);
      final v = Visit('1', 'Shop', Outcome.closed, null, DateTime.now());
      final check = expectLater(api.send(v), throwsException);
      network.toggle();
      await expectLater(api.send(v), throwsException);
      network.toggle();
      await tester.pump(const Duration(seconds: 1));
      await check;
      expect(api.accepted, isEmpty);
    },
  );
}
