import 'dart:convert';

import 'package:color_your_day/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('التواريخ والسنة الكبيسة', () {
    test('2028 كبيسة وفبراير 29، و2026 فبراير 28', () {
      expect(isLeapYear(2028), isTrue);
      expect(isLeapYear(2026), isFalse);
      expect(isLeapYear(2000), isTrue);
      expect(isLeapYear(1900), isFalse);
      expect(daysInMonths(2028)[1], 29);
      expect(daysInMonths(2026)[1], 28);
    });

    test('الأيام غير الموجودة مرفوضة', () {
      expect(isValidDate(2026, 1, 29), isFalse); // 29 فبراير 2026
      expect(isValidDate(2028, 1, 29), isTrue); // 29 فبراير 2028
      expect(isValidDate(2026, 1, 30), isFalse);
      expect(isValidDate(2026, 3, 31), isFalse); // 31 أبريل
      expect(isValidDate(2026, 0, 31), isTrue);
      expect(isValidDate(2026, 11, 31), isTrue);
      expect(isValidDate(2026, 12, 1), isFalse);
      expect(isValidDate(2026, 0, 0), isFalse);
    });
  });

  group('الصفحات الأربع الافتراضية', () {
    test('الأسماء والأقلام والألوان زي ما أحمد حددها', () {
      final pages = defaultPages();
      expect(pages.length, 4);
      expect(pages.map((p) => p.nameEn).toList(),
          ['Day mood', 'Day out', 'Day improvement', 'Day pray']);
      expect(pages[0].pens.length, 4);
      expect(pages[0].pens[0].nameAr, 'غاضب');
      expect(pages[0].pens[0].color, const Color(0xFF212121));
      expect(pages[0].pens[3].nameEn, 'happy');
      expect(pages[0].pens[3].color, const Color(0xFF81D4FA));
      expect(pages[1].pens.map((p) => p.nameAr).toList(),
          ['خرجت', 'في البيت']);
      expect(pages[2].pens[0].color, const Color(0xFFAB47BC));
      expect(pages[3].pens.length, 6);
      expect(pages[3].pens[0].nameAr, '0 صلاة');
      expect(pages[3].pens[5].nameEn, '5 prayers');
      expect(pages[3].pens[5].color, const Color(0xFFAB47BC));
    });
  });

  group('التلوين والإحصائيات', () {
    test('كل سنة وكل صفحة لوحدها', () {
      final state = AppState()
        ..year = 2026
        ..page = 0
        ..selectedPen = 3; // سعيد لبني
      expect(state.paintCell(0, 1), isTrue);
      expect(state.paintCell(0, 1), isFalse); // نفس اللون تاني = بدون تغيير
      expect(state.paintCell(0, 2), isTrue);
      expect(state.penDays(state.currentPage.pens[3]), 2);

      state.setYear(2027);
      expect(state.penDays(state.currentPage.pens[3]), 0);
      expect(state.cellColor(0, 1), isNull);
      state.setYear(2026);
      expect(state.cellColor(0, 1), const Color(0xFF81D4FA));

      state.selectPage(3);
      expect(state.statsFor(3, 2026), isEmpty);
      expect(state.statsFor(0, 2026).values.fold<int>(0, (a, b) => a + b), 2);
    });

    test('الممحاة تمسح، واليوم غير الموجود ما يتلونش', () {
      final state = AppState()
        ..year = 2026
        ..page = 0
        ..selectedPen = 0;
      expect(state.paintCell(1, 30), isFalse); // 30 فبراير
      expect(state.paintCell(1, 28), isTrue);
      state.selectedPen = -1;
      expect(state.paintCell(1, 28), isTrue);
      expect(state.cellColor(1, 28), isNull);
      expect(state.paintCell(1, 28), isFalse);
    });

    test('أسهم السنة محصورة بين 2020 و2035', () {
      final state = AppState()..year = 2026;
      state.setYear(2010);
      expect(state.year, minYear);
      state.setYear(2099);
      expect(state.year, maxYear);
    });
  });

  group('الحفظ والتحميل', () {
    test('JSON رايح جاي بيحفظ كل حاجة', () {
      final state = AppState()
        ..lang = 'en'
        ..dark = true
        ..realPens = false
        ..swipe = false
        ..accent = const Color(0xFF1E88E5)
        ..page = 3
        ..year = 2028
        ..selectedPen = 5;
      state.paintCell(1, 29); // 29 فبراير في سنة كبيسة
      state.pages[0].pens[0].customName = 'زعلان قوي';
      state.pages[1].customName = 'بره البيت';

      final restored = AppState()
        ..loadFromJson(
            jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>);
      expect(restored.lang, 'en');
      expect(restored.dark, isTrue);
      expect(restored.realPens, isFalse);
      expect(restored.swipe, isFalse);
      expect(restored.accent, const Color(0xFF1E88E5));
      expect(restored.page, 3);
      expect(restored.year, 2028);
      expect(restored.cellColor(1, 29), const Color(0xFFAB47BC));
      // الاسم اللي كتبه أحمد يفضل زي ما هو في اللغتين.
      expect(restored.pages[0].pens[0].name('ar'), 'زعلان قوي');
      expect(restored.pages[0].pens[0].name('en'), 'زعلان قوي');
      expect(restored.pages[1].name('en'), 'بره البيت');
      expect(restored.pages[0].pens.length, 4);
    });

    test('الافتراضي: عربي، وايت، أقلام حقيقية، تمرير شغال', () {
      final state = AppState();
      expect(state.lang, 'ar');
      expect(state.dark, isFalse);
      expect(state.realPens, isTrue);
      expect(state.swipe, isTrue);
    });
  });
}
