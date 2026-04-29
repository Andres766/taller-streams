import 'package:flutter_test/flutter_test.dart';

import 'package:stream_controller/main.dart';

void main() {
  testWidgets('La app arranca y muestra la pantalla de pacientes',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MediStreamApp());

    expect(find.text('MediStream UCI'), findsOneWidget);
    expect(find.text('Pacientes en cuidado intensivo'), findsOneWidget);
  });
}
