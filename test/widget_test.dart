import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coniugatto/domain/service/shared_preference_service.dart';
import 'package:coniugatto/l10n/app_localizations_en.dart';
import 'package:coniugatto/main.dart';

void main() {
  final localization = AppLocalizationsEn();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  tearDown(() => GetIt.I.reset());

  testWidgets('App starts with the introduction and can be paged through', (WidgetTester tester) async {
    // Use a phone-sized screen
    tester.view.physicalSize = const Size(1280, 2856);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Register inside the test, so that its initialization runs on the test's fake clock
    GetIt.I.registerSingleton<SharedPreferenceService>(SharedPreferenceService());

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // First page
    expect(find.text(localization.languageLevelsTitle).hitTestable(), findsOneWidget);
    expect(find.text(localization.skip).hitTestable(), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pumpAndSettle();

    // Second page
    expect(find.text(localization.languageLevelsTitle).hitTestable(), findsNothing);
    expect(find.text(localization.quizzingVerbsTitle).hitTestable(), findsOneWidget);
  });
}
