import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/screens/welcome_screen.dart';
import 'package:happy_bee/theme/app_theme.dart';

void main() {
  testWidgets('WelcomeScreen renders HappyBee MVP guardian entry actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HappyBeeTheme.lightTheme,
        home: const WelcomeScreen(),
      ),
    );

    expect(find.text('HappyBee'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Registrarse'), findsOneWidget);
    expect(
      find.text(
        'Acompañamos el cepillado diario de niños de 7 a 12 años junto a su apoderado.',
      ),
      findsOneWidget,
    );
  });
}
