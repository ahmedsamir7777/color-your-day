import 'package:home_widget/home_widget.dart';

import 'models.dart';
import 'strings.dart';

/// ويدجتان صغيران منفصلان، كل واحد لغرض واحد:
/// ١) «لوّن النهاردة»: صفحة النهاردة الحالية ولونها وقلمها.
/// ٢) «شبكة الشهر الحالي»: شبكة الشهر الحالي مصغرة بألوان الصفحة الحالية.
/// البيانات بتتكتب بتاريخ اليوم، فبعد نص الليل الويدجت يعرض «يوم جديد»
/// بدل بيانات امبارح لحد ما التطبيق يتفتح ويحدّثها.
Future<void> syncWidgets(AppState state) async {
  try {
    final s = S(state.lang);
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final page = state.currentPage;
    final todayColor =
        state.painted['${state.page}-${now.year}-${now.month - 1}-${now.day}'];

    String todayLabel = s.todayWidget;
    String todaySub = page.name(state.lang);
    if (todayColor != null) {
      for (final pen in page.pens) {
        if (pen.color.toARGB32() == todayColor) {
          todayLabel = pen.name(state.lang);
          break;
        }
      }
    } else {
      todaySub = state.lang == 'en'
          ? '${page.name(state.lang)} — not colored yet'
          : '${page.name(state.lang)} — لسه ما اتلونش';
    }

    // شبكة الشهر الحالي: 31 خانة، كل خانة لون ARGB أو 0 لو فاضية/غير موجودة.
    final dim = daysInMonths(now.year)[now.month - 1];
    final monthCells = <String>[];
    for (var d = 1; d <= 31; d++) {
      if (d > dim) {
        monthCells.add('-1');
      } else {
        monthCells.add(
            '${state.painted['${state.page}-${now.year}-${now.month - 1}-$d'] ?? 0}');
      }
    }

    await HomeWidget.saveWidgetData<String>('cyd_date', today);
    await HomeWidget.saveWidgetData<String>('cyd_today_label', todayLabel);
    await HomeWidget.saveWidgetData<String>('cyd_today_sub', todaySub);
    await HomeWidget.saveWidgetData<int>('cyd_today_color', todayColor ?? 0);
    await HomeWidget.saveWidgetData<String>(
        'cyd_month_title',
        '${s.monthsFull[now.month - 1]} ${now.year} · ${page.name(state.lang)}');
    await HomeWidget.saveWidgetData<String>(
        'cyd_month_cells', monthCells.join(','));
    await HomeWidget.saveWidgetData<int>('cyd_month_today', now.day);
    await HomeWidget.updateWidget(
        name: 'TodayWidgetProvider', androidName: 'TodayWidgetProvider');
    await HomeWidget.updateWidget(
        name: 'MonthGridWidgetProvider',
        androidName: 'MonthGridWidgetProvider');
  } catch (_) {
    // الويدجت مش أساسي لعمل التطبيق؛ أي فشل هنا ما يوقعش الواجهة.
  }
}
