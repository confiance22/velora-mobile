import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/network/network_status.dart';
import 'package:velora_app/core/widgets/offline_banner.dart';

const String _offlineMessage = 'Offline — showing the last known data';

Widget _harness() {
  return const MaterialApp(
    home: Scaffold(
      body: Column(children: <Widget>[OfflineBanner(), Text('Content')]),
    ),
  );
}

void main() {
  setUp(() {
    offlineNotifier.value = false;
  });

  tearDown(() {
    offlineNotifier.value = false;
  });

  testWidgets('stays hidden on first paint when online', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pump();

    expect(find.text(_offlineMessage), findsNothing);
  });

  testWidgets('pushes content down when offline', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pump();
    final onlineY = tester.getCenter(find.text('Content')).dy;

    offlineNotifier.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(_offlineMessage), findsOneWidget);
    expect(tester.getCenter(find.text('Content')).dy, greaterThan(onlineY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a recovery toast after coming back online', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pump();

    offlineNotifier.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    offlineNotifier.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(_offlineMessage), findsNothing);
    expect(find.text('Back online'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
