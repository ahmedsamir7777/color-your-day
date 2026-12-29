import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// قلم واحد: اسم بالعربي والإنجليزي ولون. لو أحمد غيّر الاسم بنفسه
/// ([customName]) يفضل الاسم زي ما كتبه في اللغتين.
class Pen {
  Pen({
    required this.nameAr,
    required this.nameEn,
    required this.color,
    this.customName,
  });

  String nameAr;
  String nameEn;
  Color color;

  /// اسم كتبه أحمد بنفسه؛ لو موجود يظهر في اللغتين زي ما هو.
  String? customName;

  String name(String lang) =>
      customName ?? (lang == 'en' ? nameEn : nameAr);

  Map<String, dynamic> toJson() => {
        'ar': nameAr,
        'en': nameEn,
        'c': color.toARGB32(),
        if (customName != null) 'custom': customName,
      };

  factory Pen.fromJson(Map<String, dynamic> j) => Pen(
        nameAr: j['ar'] as String? ?? '',
        nameEn: j['en'] as String? ?? '',
        color: Color(j['c'] as int? ?? 0xFF757575),
        customName: j['custom'] as String?,
      );

  Pen copy() => Pen(
      nameAr: nameAr, nameEn: nameEn, color: color, customName: customName);
}

/// صفحة واحدة من الأربع صفحات، بأقلامها الخاصة.
class PageDef {
  PageDef({required this.nameAr, required this.nameEn, required this.pens, this.customName});

  String nameAr;
  String nameEn;
  String? customName;
  List<Pen> pens;

  String name(String lang) =>
      customName ?? (lang == 'en' ? nameEn : nameAr);

  Map<String, dynamic> toJson() => {
        'ar': nameAr,
        'en': nameEn,
        if (customName != null) 'custom': customName,
        'pens': pens.map((p) => p.toJson()).toList(),
      };

  factory PageDef.fromJson(Map<String, dynamic> j) => PageDef(
        nameAr: j['ar'] as String? ?? '',
        nameEn: j['en'] as String? ?? '',
        customName: j['custom'] as String?,
        pens: (j['pens'] as List? ?? [])
            .map((e) => Pen.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

/// الصفحات الأربع بأقلامها وألوانها زي ما أحمد حددها بالظبط.
List<PageDef> defaultPages() => [
      PageDef(nameAr: 'مزاج اليوم', nameEn: 'Day mood', pens: [
        Pen(nameAr: 'غاضب', nameEn: 'angry', color: const Color(0xFF212121)),
        Pen(nameAr: 'حزين', nameEn: 'sad', color: const Color(0xFF1A237E)),
        Pen(nameAr: 'متوتر', nameEn: 'nervous', color: const Color(0xFF43A047)),
        Pen(nameAr: 'سعيد', nameEn: 'happy', color: const Color(0xFF81D4FA)),
      ]),
      PageDef(nameAr: 'خروج اليوم', nameEn: 'Day out', pens: [
        Pen(nameAr: 'خرجت', nameEn: 'went out', color: const Color(0xFF43A047)),
        Pen(nameAr: 'في البيت', nameEn: 'at home', color: const Color(0xFFFDD835)),
      ]),
      PageDef(nameAr: 'تحسين اليوم', nameEn: 'Day improvement', pens: [
        Pen(nameAr: 'منتج', nameEn: 'productive', color: const Color(0xFFAB47BC)),
        Pen(
            nameAr: 'غير منتج',
            nameEn: 'unproductive',
            color: const Color(0xFFFB8C00)),
      ]),
      PageDef(nameAr: 'صلوات اليوم', nameEn: 'Day pray', pens: [
        Pen(nameAr: '0 صلاة', nameEn: '0 prayers', color: const Color(0xFF1A237E)),
        Pen(nameAr: '1 صلاة', nameEn: '1 prayer', color: const Color(0xFF29B6F6)),
        Pen(nameAr: '2 صلاة', nameEn: '2 prayers', color: const Color(0xFFEC407A)),
        Pen(nameAr: '3 صلاة', nameEn: '3 prayers', color: const Color(0xFFC0CA33)),
        Pen(nameAr: '4 صلاة', nameEn: '4 prayers', color: const Color(0xFF43A047)),
        Pen(nameAr: '5 صلاة', nameEn: '5 prayers', color: const Color(0xFFAB47BC)),
      ]),
    ];

/// لوحة ألوان التطبيق (لون التمييز) في الإعدادات.
const List<Color> accentPalette = [
  Color(0xFFEF7D00),
  Color(0xFFE53935),
  Color(0xFFEC407A),
  Color(0xFFAB47BC),
  Color(0xFF5E35B1),
  Color(0xFF1A237E),
  Color(0xFF1E88E5),
  Color(0xFF29B6F6),
  Color(0xFF00897B),
  Color(0xFF43A047),
  Color(0xFFC0CA33),
  Color(0xFFFDD835),
  Color(0xFF8D6E63),
  Color(0xFF757575),
  Color(0xFF212121),
];

/// ألوان تعديل الأقلام.
const List<Color> penPalette = [
  Color(0xFF212121),
  Color(0xFF757575),
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFFFDD835),
  Color(0xFFC0CA33),
  Color(0xFF43A047),
  Color(0xFF00897B),
  Color(0xFF29B6F6),
  Color(0xFF81D4FA),
  Color(0xFF1E88E5),
  Color(0xFF1A237E),
  Color(0xFF5E35B1),
  Color(0xFFAB47BC),
  Color(0xFFEC407A),
  Color(0xFF8D6E63),
];

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// عدد أيام كل شهر في سنة معينة (فبراير 29 في الكبيسة بس).
List<int> daysInMonths(int year) =>
    [31, isLeapYear(year) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

bool isValidDate(int year, int month, int day) =>
    month >= 0 && month < 12 && day >= 1 && day <= daysInMonths(year)[month];

const int minYear = 2020;
const int maxYear = 2035;

/// حالة التطبيق كلها: الإعدادات والصفحات والمربعات الملونة.
/// المربعات مفتاحها «صفحة-سنة-شهر-يوم» وقيمتها لون ARGB.
class AppState extends ChangeNotifier {
  AppState();

  String lang = 'ar'; // ar | en
  bool dark = false; // الافتراضي وايت
  bool realPens = true; // أقلام حقيقية | أزرار ملونة
  bool swipe = true; // تبديل الصفحات بالتمرير
  Color accent = const Color(0xFFEF7D00);
  int page = 0;
  int year = DateTime.now().year.clamp(minYear, maxYear);
  int selectedPen = 3; // سعيد في أول صفحة، زي المعاينة
  List<PageDef> pages = defaultPages();

  /// page-year-month-day -> color ARGB
  Map<String, int> painted = {};

  static const _key = 'color_your_day_v1';

  PageDef get currentPage => pages[page];

  Pen? get currentPen {
    final pens = currentPage.pens;
    if (selectedPen < 0 || selectedPen >= pens.length) return null;
    return pens[selectedPen];
  }

  bool get eraserSelected => selectedPen < 0;

  String cellKey(int month, int day, {int? pg, int? yr}) =>
      '${pg ?? page}-${yr ?? year}-$month-$day';

  Color? cellColor(int month, int day) {
    final v = painted[cellKey(month, day)];
    return v == null ? null : Color(v);
  }

  /// يلوّن أو يمسح مربع. بيرجع true لو حصل تغيير فعلي.
  bool paintCell(int month, int day) {
    if (!isValidDate(year, month, day)) return false;
    final key = cellKey(month, day);
    if (eraserSelected) {
      if (!painted.containsKey(key)) return false;
      painted.remove(key);
    } else {
      final pen = currentPen;
      if (pen == null) return false;
      final argb = pen.color.toARGB32();
      if (painted[key] == argb) return false;
      painted[key] = argb;
    }
    notifyListeners();
    save();
    return true;
  }

  /// إحصائية الصفحة والسنة الحاليين: كل قلم اتستخدم كام يوم.
  /// العدّ باللون، فلو قلمين بنفس اللون في نفس الصفحة بيتحسبوا مع بعض.
  Map<int, int> statsFor(int pg, int yr) {
    final prefix = '$pg-$yr-';
    final counts = <int, int>{};
    painted.forEach((k, v) {
      if (k.startsWith(prefix)) counts[v] = (counts[v] ?? 0) + 1;
    });
    return counts;
  }

  int penDays(Pen pen) =>
      statsFor(page, year)[pen.color.toARGB32()] ?? 0;

  void selectPage(int i) {
    if (i < 0 || i >= pages.length || i == page) return;
    page = i;
    selectedPen = 0;
    notifyListeners();
    save();
  }

  void setYear(int y) {
    final clamped = y.clamp(minYear, maxYear);
    if (clamped == year) return;
    year = clamped;
    notifyListeners();
    save();
  }

  void update(void Function() fn) {
    fn();
    notifyListeners();
    save();
  }

  Map<String, dynamic> toJson() => {
        'lang': lang,
        'dark': dark,
        'realPens': realPens,
        'swipe': swipe,
        'accent': accent.toARGB32(),
        'page': page,
        'year': year,
        'selectedPen': selectedPen,
        'pages': pages.map((p) => p.toJson()).toList(),
        'painted': painted,
      };

  void loadFromJson(Map<String, dynamic> j) {
    lang = j['lang'] as String? ?? 'ar';
    dark = j['dark'] as bool? ?? false;
    realPens = j['realPens'] as bool? ?? true;
    swipe = j['swipe'] as bool? ?? true;
    accent = Color(j['accent'] as int? ?? 0xFFEF7D00);
    page = (j['page'] as int? ?? 0).clamp(0, 3);
    year = (j['year'] as int? ?? DateTime.now().year).clamp(minYear, maxYear);
    selectedPen = j['selectedPen'] as int? ?? 0;
    final savedPages = j['pages'] as List?;
    if (savedPages != null && savedPages.isNotEmpty) {
      pages = savedPages
          .map((e) => PageDef.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      for (final p in pages) {
        if (p.pens.isEmpty) {
          p.pens.add(Pen(
              nameAr: 'قلم', nameEn: 'pen', color: const Color(0xFF43A047)));
        }
      }
      page = page.clamp(0, pages.length - 1);
    }
    final savedPainted = j['painted'] as Map?;
    if (savedPainted != null) {
      painted = savedPainted
          .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
    }
    if (selectedPen >= currentPage.pens.length) selectedPen = 0;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        loadFromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // بيانات تالفة: نبدأ من الافتراضي بدل ما التطبيق يقع.
      }
    }
    notifyListeners();
  }

  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(toJson()));
    } catch (_) {
      // الحفظ ما يوقعش الواجهة أبدًا (مثلًا في اختبارات الوحدة).
    }
  }
}
