import 'package:egypt_explorer/core/app_locale.dart';
import 'package:egypt_explorer/core/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => AppLocale.setLanguage('English'));

  testWidgets(
      'saved Arabic language switches translated text and app direction',
      (tester) async {
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: AppLocale.value,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  Text('Plan Trip'.tr(context)),
                  Text(AppStrings.text(context, '3 days ago')),
                  Text(AppStrings.text(context, '2 saved places')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Plan Trip'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.ltr);

    AppLocale.setLanguage('العربية');
    await tester.pumpAndSettle();

    expect(find.text('خطط لرحلة'), findsOneWidget);
    expect(find.text('منذ 3 أيام'), findsOneWidget);
    expect(find.text('2 أماكن محفوظة'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
  });
}
