import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:literatura_mais/app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Busca no catálogo e abre a ficha de uma obra', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Obras'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'dom casmurro');
    await tester.pumpAndSettle();
    expect(find.text('Dom Casmurro'), findsOneWidget);
    expect(find.text('1 OBRA'), findsOneWidget);

    await tester.ensureVisible(find.text('VER FICHA'));
    await tester.tap(find.text('VER FICHA'));
    await tester.pumpAndSettle();
    expect(find.text('Ficha da obra'), findsOneWidget);
    expect(find.text('Resumo'), findsOneWidget);
    expect(find.textContaining('Machado de Assis ·'), findsOneWidget);
  });
}
