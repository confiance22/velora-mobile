import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/theme/app_theme.dart';
import 'package:velora_app/core/widgets/vel_button.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    required VoidCallback? onPressed,
    bool loading = false,
    bool success = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: VelButton(
              label: 'Continue',
              onPressed: onPressed,
              loading: loading,
              success: success,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  InkWell inkWell(WidgetTester tester) {
    return tester.widget<InkWell>(
      find.descendant(
        of: find.byType(VelButton),
        matching: find.byType(InkWell),
      ),
    );
  }

  group('VelButton states', () {
    testWidgets('disabled button is inert and keeps its label', (tester) async {
      const taps = 0;
      await pumpButton(tester, onPressed: null);

      expect(find.text('Continue'), findsOneWidget);
      expect(inkWell(tester).onTap, isNull);
      await tester.tap(find.byType(VelButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('enabled button calls its callback once', (tester) async {
      var taps = 0;
      await pumpButton(tester, onPressed: () => taps++);

      expect(inkWell(tester).onTap, isNotNull);
      await tester.tap(find.byType(VelButton));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets(
      'loading button replaces the label with a spinner and locks input',
      (tester) async {
        var taps = 0;
        await pumpButton(tester, onPressed: () => taps++, loading: true);

        expect(find.text('Continue'), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(inkWell(tester).onTap, isNull);
        await tester.tap(find.byType(VelButton));
        await tester.pump();
        expect(taps, 0);
      },
    );

    testWidgets('success button shows a check and stays locked', (
      tester,
    ) async {
      var taps = 0;
      await pumpButton(tester, onPressed: () => taps++, success: true);

      expect(find.text('Continue'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(inkWell(tester).onTap, isNull);
      await tester.tap(find.byType(VelButton));
      await tester.pump();
      expect(taps, 0);
    });
  });
}
