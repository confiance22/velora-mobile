import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:velora_app/core/theme/app_theme.dart';
import 'package:velora_app/core/widgets/vel_field.dart';

void main() {
  String? validateEmail(String? value) {
    if (value == null || !value.contains('@') || value.endsWith('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  Finder labeled(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    );
  }

  Future<TextEditingController> pumpField(
    WidgetTester tester, {
    String? Function(String?)? validator,
  }) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: VelField(
              key: const Key('email-field'),
              label: 'Email address',
              controller: controller,
              prefixIcon: PhosphorIconsRegular.envelope,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              validator: validator ?? validateEmail,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return controller;
  }

  group('VelField', () {
    testWidgets('renders a 64px tile with an ink icon badge', (tester) async {
      await pumpField(tester);

      final size = tester.getSize(find.byKey(const Key('email-field')));
      expect(size.height, 64);
      expect(labeled('Field icon'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('EMAIL ADDRESS'), findsNothing);
    });

    testWidgets('floats the label and offers email domain chips', (
      tester,
    ) async {
      final controller = await pumpField(tester);

      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'rider');
      await tester.pump();

      expect(find.text('EMAIL ADDRESS'), findsOneWidget);
      expect(labeled('Use @gmail.com'), findsOneWidget);
      expect(labeled('Use @outlook.com'), findsOneWidget);

      final gmailChip = tester.widget<InkWell>(
        find.widgetWithText(InkWell, '@gmail.com'),
      );
      gmailChip.onTap!();
      await tester.pump();

      expect(controller.text, 'rider@gmail.com');
      expect(labeled('Valid field'), findsOneWidget);
    });

    testWidgets('shows validation, a check and a clear control', (
      tester,
    ) async {
      final controller = await pumpField(tester);

      await tester.enterText(find.byType(TextField), 'not-an-email');
      await tester.pump();
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(labeled('Valid field'), findsNothing);

      await tester.enterText(find.byType(TextField), 'rider@velora.com');
      await tester.pump();
      expect(find.text('Enter a valid email'), findsNothing);
      expect(labeled('Valid field'), findsOneWidget);
      expect(labeled('Clear field'), findsOneWidget);

      await tester.tap(labeled('Clear field'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(labeled('Valid field'), findsNothing);
    });
  });
}
