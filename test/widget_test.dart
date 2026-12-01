import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizen_app/main.dart';

void main() {
  testWidgets('muestra la pantalla de carga al iniciar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BachesCitizenApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
