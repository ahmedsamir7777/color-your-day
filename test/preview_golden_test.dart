import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:color_your_day/main.dart';
import 'package:color_your_day/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// لقطات معاينة للمراجعة البصرية (golden) بخط عربي حقيقي.
/// البيانات الملونة هنا عينة للمعاينة بس، مش في التطبيق.
Future<void> _loadFonts() async {
  final fontsDir =
      '${Platform.environment['HOME']}/workspace/tools/apksim-test/apksim-0.109.0-linux-x64/work/runtime/fonts';
  final mf =
      '${Platform.environment['HOME']}/workspace/android-dev/flutter/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto')
    ..addFont(File('$mf/Roboto-Regular.ttf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)))
    ..addFont(File('$mf/Roboto-Bold.ttf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)));
  await roboto.load();
  final naskh = FontLoader('Noto Naskh Arabic')
    ..addFont(File('$fontsDir/NotoNaskhArabic-Regular.ttf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)))
    ..addFont(File('$fontsDir/NotoNaskhArabic-Bold.ttf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)));
  await naskh.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(File(
            '${Platform.environment['HOME']}/workspace/android-dev/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytes()
        .then((b) => ByteData.view(b.buffer)));
  await icons.load();
}

AppState _seededState() {
  final state = AppState()..year = 2026;
  final rnd = Random(42);
  final dim = daysInMonths(2026);
  const dens = [0.62, 0.8, 0.7, 0.85];
  for (var pg = 0; pg < 4; pg++) {
    for (var m = 0; m < 12; m++) {
      for (var d = 1; d <= dim[m]; d++) {
        if (m == 11 && d >= 29) continue;
        if (rnd.nextDouble() < dens[pg]) {
          final pens = state.pages[pg].pens;
          state.painted['$pg-2026-$m-$d'] =
              pens[rnd.nextInt(pens.length)].color.toARGB32();
        }
      }
    }
  }
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpPhone(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(_loadFonts);
    await tester.pumpWidget(ColorYourDayApp(state: state));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('preview home swipe mode', (tester) async {
    await pumpPhone(tester, _seededState());
    await expectLater(find.byType(ColorYourDayApp),
        matchesGoldenFile('goldens/preview-home.png'));
  });

  testWidgets('preview settings gear page', (tester) async {
    await pumpPhone(tester, _seededState());
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    await expectLater(find.byType(ColorYourDayApp),
        matchesGoldenFile('goldens/preview-settings.png'));
  });

  testWidgets('preview dark english', (tester) async {
    final state = _seededState()
      ..dark = true
      ..lang = 'en';
    await pumpPhone(tester, state);
    await expectLater(find.byType(ColorYourDayApp),
        matchesGoldenFile('goldens/preview-dark-english.png'));
  });
}
