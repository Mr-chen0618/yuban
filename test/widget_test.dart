import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/core/network/connectivity/network_state.dart';
import 'package:flutter_ios_youbanliao2/core/network/offline_queue/offline_queue_state.dart';
import 'package:flutter_ios_youbanliao2/core/network/providers/network_providers.dart';
import 'package:flutter_ios_youbanliao2/core/network/providers/offline_queue_state_provider.dart';
import 'package:flutter_ios_youbanliao2/features/example/presentation/pages/example_page.dart';
import 'package:flutter_ios_youbanliao2/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Application smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          networkStateProvider.overrideWith(
            (ref) => Stream<NetworkState>.value(
              const NetworkState(Reachability.online),
            ),
          ),
          offlineQueueStateProvider.overrideWith(
            (ref) => Stream<OfflineQueueState>.value(OfflineQueueState.empty),
          ),
        ],
        child: const Application(startPage: ExamplePage()),
      ),
    );

    await tester.pump();

    final home = find.text('ExamplePage');
    expect(home, findsOneWidget);

    Navigator.of(tester.element(home)).pushNamed('/example');
    await tester.pumpAndSettle();
    expect(find.text('该页面不存在或已失效'), findsOneWidget);
    expect(home, findsNothing);

    Navigator.of(tester.element(find.text('页面不可用'))).pop();
    await tester.pumpAndSettle();
    expect(home, findsOneWidget);
  });
}
