// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap
// and scroll gestures. You can also use WidgetTester to find child
// widgets in the widget tree, read text, and verify that the widget tree
// matches the expected state.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestion_contacts/main.dart';

void main() {
  testWidgets('L\'application démarre sans crash', (WidgetTester tester) async {
    // Construit notre appli et déclenche un frame
    await tester.pumpWidget(const MyApp());

    // Vérifie simplement que l'appli s'affiche sans planter
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget); // ou le texte que tu vois au démarrage
  });
}