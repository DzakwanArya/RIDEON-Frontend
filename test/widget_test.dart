import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/app.dart';
import 'package:rideon/core/theme/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Menguji tampilan awal aplikasi
  testWidgets('RIDEON application smoke test', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const RideonApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('RIDEON'), findsWidgets);
    expect(find.text('Ride Smart, Earn More'), findsOneWidget);
    expect(find.text('Routing & Navigation Ready'), findsOneWidget);
  });

  // Menguji perubahan dan penyimpanan tema
  test('ThemeProvider saves and loads theme', () async {
    final provider = ThemeProvider();

    await provider.setThemeMode(ThemeMode.dark);

    expect(provider.themeMode, ThemeMode.dark);

    final restoredProvider = ThemeProvider();
    await restoredProvider.loadTheme();

    expect(restoredProvider.themeMode, ThemeMode.dark);

    provider.dispose();
    restoredProvider.dispose();
  });

  // Menguji mode tema bawaan
  test('ThemeProvider defaults to system mode', () async {
    final provider = ThemeProvider();

    await provider.loadTheme();

    expect(provider.themeMode, ThemeMode.system);

    provider.dispose();
  });
}
