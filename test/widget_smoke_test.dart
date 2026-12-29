import 'package:color_your_day/main.dart';
import 'package:color_your_day/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('الشاشة الرئيسية: أسماء الصفحات فوق في مود التمرير والترس موجود',
      (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final state = AppState()..year = 2026;
    await tester.pumpWidget(ColorYourDayApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    // أسماء الصفحات فوق مكان «لوّن يومك» في مود التمرير.
    expect(find.text('مزاج اليوم'), findsWidgets);
    expect(find.text('صلوات اليوم'), findsWidgets);
    expect(find.text('لوّن '), findsNothing);
    // الترس وأسهم السنة.
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    // أقلام الصفحة الأولى.
    expect(find.text('غاضب'), findsWidgets);
    expect(find.text('سعيد'), findsWidgets);
    expect(find.text('ممحاة'), findsWidgets);
  });

  testWidgets('صفحة الترس: اسم التطبيق واللغة والمظهر ولوحة الألوان',
      (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final state = AppState()..year = 2026;
    await tester.pumpWidget(ColorYourDayApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('شكل الأقلام'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('وايت'), findsOneWidget);
    expect(find.text('دارك'), findsOneWidget);
    expect(find.text('تبديل الصفحات بالتمرير'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('لون التطبيق'), 200);
    expect(find.textContaining('لون التطبيق'), findsOneWidget);
  });

  testWidgets('الإنجليزي بيقلب أسماء الصفحات والأقلام', (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final state = AppState()
      ..year = 2026
      ..lang = 'en';
    await tester.pumpWidget(ColorYourDayApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Day mood'), findsWidgets);
    expect(find.text('Day pray'), findsWidgets);
    expect(find.text('angry'), findsWidgets);
    expect(find.text('happy'), findsWidgets);
  });
}
