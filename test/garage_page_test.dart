import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motoscan/garage_page.dart';
import 'package:motoscan/garage_storage.dart';

void main() {
  testWidgets('Le garage charge les motos enregistrées et permet de les supprimer', (tester) async {
    await enregistrerGarage([
      {'make': 'Yamaha', 'model': 'MT-07', 'year': '2022'},
    ]);

    await tester.pumpWidget(const MaterialApp(home: GaragePage()));
    await tester.pumpAndSettle();
    expect(find.text('Yamaha MT-07'), findsOneWidget);

    await tester.tap(find.byTooltip('Supprimer du garage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Yamaha MT-07'), findsNothing);
    expect(await chargerGarage(), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
