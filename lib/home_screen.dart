import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'pen_widgets.dart';
import 'settings_screen.dart';
import 'strings.dart';
import 'updater.dart';
import 'widget_sync.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _gridKey = GlobalKey();
  final _penAreaKey = GlobalKey();

  // القلم الطاير أثناء السحب.
  Offset? _dragPos;
  int? _dragPen; // -1 = ممحاة

  // تتبع تمرير تبديل الصفحات.
  Offset? _swipeStart;
  bool _swipeExcluded = false;
  int _slideDir = 1;

  // دوسة الشبكة في وضع الأزرار (تلوين عند الرفع لو ما اتحركش).
  Offset? _chipDownPos;
  (int, int)? _chipDownCell;

  AppState get state => widget.state;
  S get s => S(state.lang);
  bool get rtl => state.lang != 'en';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      syncWidgets(state);
      _silentUpdateCheck();
    });
  }

  Future<void> _silentUpdateCheck() async {
    try {
      final info = await checkForUpdate();
      if (info == null || !mounted) return;
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.updateAvailable(info.version)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.later)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.updateNow)),
          ],
        ),
      );
      if (go != true || !mounted) return;
      if (!await canInstallUpdates()) {
        if (!mounted) return;
        final open = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(s.installPermissionTitle),
            content: Text(s.installPermissionBody),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(s.cancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(s.openSettings)),
            ],
          ),
        );
        if (open == true) await openInstallSettings();
        return;
      }
      await downloadAndInstall(info);
    } catch (_) {
      // الفحص التلقائي صامت؛ الفحص اليدوي في الإعدادات بيوري السبب.
    }
  }

  // ---------- هندسة الشبكة والتلوين ----------

  /// يحوّل نقطة عامة على الشاشة لخلية (شهر، يوم) أو null لو بره الشبكة.
  (int, int)? _cellAt(Offset global) {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final local = box.globalToLocal(global);
    final w = box.size.width;
    final h = box.size.height;
    const dayColW = 22.0;
    const gap = 2.0;
    const headerH = 16.0;
    final cellW = (w - dayColW - gap - 11 * gap) / 12;
    final cellH = (h - headerH - gap - 30 * gap) / 31;
    final xFromStart = rtl ? w - local.dx : local.dx;
    final cx = xFromStart - dayColW - gap;
    if (cx < 0) return null;
    final month = (cx / (cellW + gap)).floor();
    if (month < 0 || month > 11) return null;
    if (cx - month * (cellW + gap) > cellW) return null; // في الفجوة
    final cy = local.dy - headerH - gap;
    if (cy < 0) return null;
    final day = (cy / (cellH + gap)).floor() + 1;
    if (day < 1 || day > 31) return null;
    if (cy - (day - 1) * (cellH + gap) > cellH) return null;
    if (!isValidDate(state.year, month, day)) return null;
    return (month, day);
  }

  void _paintAt(Offset global) {
    final cell = _cellAt(global);
    if (cell == null) return;
    if (state.paintCell(cell.$1, cell.$2)) {
      HapticFeedback.selectionClick();
    }
  }

  bool _insideKey(GlobalKey key, Offset global) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final local = box.globalToLocal(global);
    return local.dx >= 0 &&
        local.dy >= 0 &&
        local.dx <= box.size.width &&
        local.dy <= box.size.height;
  }

  // ---------- تبديل الصفحات ----------

  void _goPage(int i, {int dir = 1}) {
    if (i < 0 || i >= state.pages.length || i == state.page) return;
    setState(() => _slideDir = dir);
    state.selectPage(i);
    HapticFeedback.selectionClick();
    syncWidgets(state);
  }

  void _onSwipeUp(Offset end) {
    final start = _swipeStart;
    _swipeStart = null;
    if (start == null || _swipeExcluded || !state.swipe) return;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    if (dx.abs() < 55 || dx.abs() < dy.abs() * 1.5) return;
    // عربي: سحب لليمين = الصفحة اللي بعدها. إنجليزي: سحب لشمال = اللي بعدها.
    final next = rtl ? dx > 0 : dx < 0;
    _goPage(state.page + (next ? 1 : -1), dir: next ? 1 : -1);
  }

  // ---------- تعديل الأقلام والصفحات ----------

  Future<void> _editPen(int index) async {
    final page = state.currentPage;
    final pen = page.pens[index];
    final controller =
        TextEditingController(text: pen.customName ?? pen.name(state.lang));
    var color = pen.color;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(s.editPen),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(labelText: s.nameLabel),
                ),
                const SizedBox(height: 14),
                Text(s.colorLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in penPalette)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setLocal(() => color = c),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Theme.of(ctx).colorScheme.outlineVariant,
                                width: 2),
                            boxShadow: color == c
                                ? [
                                    BoxShadow(
                                        color: Theme.of(ctx)
                                            .colorScheme
                                            .onSurface,
                                        spreadRadius: 2)
                                  ]
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (page.pens.length > 1)
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'delete'),
                child: Text(s.deletePen,
                    style: TextStyle(
                        color: Theme.of(ctx).colorScheme.error)),
              ),
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, 'save'),
                child: Text(s.save)),
          ],
        ),
      ),
    );
    if (result == 'save') {
      state.update(() {
        final name = controller.text.trim();
        if (name.isNotEmpty) pen.customName = name;
        pen.color = color;
      });
      syncWidgets(state);
    } else if (result == 'delete' && page.pens.length > 1) {
      state.update(() {
        page.pens.removeAt(index);
        if (state.selectedPen >= page.pens.length) {
          state.selectedPen = page.pens.length - 1;
        }
      });
      syncWidgets(state);
    }
    if (mounted) setState(() {});
  }

  Future<void> _addPen() async {
    final page = state.currentPage;
    final controller = TextEditingController(text: s.newPen);
    var color = penPalette[page.pens.length % penPalette.length];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(s.addPen),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(labelText: s.nameLabel),
                ),
                const SizedBox(height: 14),
                Text(s.colorLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in penPalette)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setLocal(() => color = c),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Theme.of(ctx).colorScheme.outlineVariant,
                                width: 2),
                            boxShadow: color == c
                                ? [
                                    BoxShadow(
                                        color: Theme.of(ctx)
                                            .colorScheme
                                            .onSurface,
                                        spreadRadius: 2)
                                  ]
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.save)),
          ],
        ),
      ),
    );
    if (ok == true) {
      final name = controller.text.trim();
      state.update(() {
        page.pens.add(Pen(
          nameAr: name.isEmpty ? s.newPen : name,
          nameEn: name.isEmpty ? s.newPen : name,
          color: color,
          customName: name.isEmpty ? null : name,
        ));
        state.selectedPen = page.pens.length - 1;
      });
      syncWidgets(state);
      if (mounted) setState(() {});
    }
  }

  Future<void> _editPageName(int index) async {
    final page = state.pages[index];
    final controller =
        TextEditingController(text: page.customName ?? page.name(state.lang));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.editPage),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: s.nameLabel),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: Text(s.save)),
        ],
      ),
    );
    if (ok == true) {
      final name = controller.text.trim();
      if (name.isNotEmpty) {
        state.update(() => page.customName = name);
        syncWidgets(state);
        if (mounted) setState(() {});
      }
    }
  }

  // ---------- البناء ----------

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (e) {
                _swipeStart = e.position;
                _swipeExcluded = _insideKey(_penAreaKey, e.position) ||
                    (state.realPens && _insideKey(_gridKey, e.position));
              },
              onPointerUp: (e) => _onSwipeUp(e.position),
              onPointerCancel: (_) => _swipeStart = null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(scheme),
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 8),
                      child: Text(
                        s.pageYear(
                            state.currentPage.name(state.lang), state.year),
                        style: TextStyle(
                            fontSize: 12.5, color: scheme.onSurfaceVariant),
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        transitionBuilder: (child, anim) {
                          final begin = Offset(
                              (rtl ? -1 : 1) * _slideDir * 0.08, 0);
                          return SlideTransition(
                            position: Tween(begin: begin, end: Offset.zero)
                                .animate(anim),
                            child: FadeTransition(opacity: anim, child: child),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey('${state.page}-${state.year}'),
                          child: _grid(scheme),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Text(
                        state.realPens ? s.hintReal : s.hintChips,
                        style: TextStyle(
                            fontSize: 12, color: scheme.onSurfaceVariant),
                      ),
                    ),
                    KeyedSubtree(key: _penAreaKey, child: _penArea(scheme)),
                    _stats(scheme),
                    _dots(scheme),
                    if (!state.swipe) _tabs(scheme),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        state.swipe ? s.noteSwipe : s.noteNoSwipe,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11, color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_dragPos != null && _dragPen != null) _floatingPen(),
          ],
        ),
      ),
    );
  }

  Widget _header(ColorScheme scheme) {
    return Row(
      children: [
        // الترس: على اليمين في العربي وعلى الشمال في الإنجليزي
        // لأنه أول عنصر في الصف واتجاه الصف بيتبع اللغة.
        IconButton(
          icon: const Icon(Icons.settings),
          tooltip: s.settings,
          style: IconButton.styleFrom(
            backgroundColor: scheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () async {
            await Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SettingsScreen(
                state: state,
                onChanged: () {
                  if (mounted) setState(() {});
                  syncWidgets(state);
                },
              ),
            ));
            if (mounted) setState(() {});
            syncWidgets(state);
          },
        ),
        const SizedBox(width: 8),
        if (state.swipe)
          // مود التمرير: أسماء الصفحات فوق مكان «لوّن يومك».
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < state.pages.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    _pageNameChip(i, scheme),
                  ],
                ],
              ),
            ),
          )
        else
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: s.en ? 'Color ' : 'لوّن '),
                TextSpan(
                    text: s.en ? 'Your Day' : 'يومك',
                    style: TextStyle(color: state.accent)),
              ]),
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
        const SizedBox(width: 4),
        _yearSelector(scheme),
      ],
    );
  }

  Widget _pageNameChip(int i, ColorScheme scheme) {
    final selected = state.page == i;
    return Material(
      color: selected ? state.accent : scheme.surfaceContainerHighest,
      shape: StadiumBorder(
          side: BorderSide(
              color: selected ? state.accent : scheme.outlineVariant)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _goPage(i, dir: i > state.page ? 1 : -1),
        onLongPress: () => _editPageName(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Text(
            state.pages[i].name(state.lang),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected
                  ? (state.accent.computeLuminance() > 0.55
                      ? const Color(0xFF263238)
                      : Colors.white)
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _yearSelector(ColorScheme scheme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(rtl ? Icons.chevron_right : Icons.chevron_left,
              color: state.accent),
          onPressed: state.year > minYear
              ? () {
                  state.setYear(state.year - 1);
                  setState(() {});
                }
              : null,
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 64),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('${state.year}',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(rtl ? Icons.chevron_left : Icons.chevron_right,
              color: state.accent),
          onPressed: state.year < maxYear
              ? () {
                  state.setYear(state.year + 1);
                  setState(() {});
                }
              : null,
        ),
      ],
    );
  }

  Widget _grid(ColorScheme scheme) {
    final dim = daysInMonths(state.year);
    final now = DateTime.now();
    return LayoutBuilder(
      builder: (context, constraints) {
        const dayColW = 22.0;
        const gap = 2.0;
        const headerH = 16.0;
        final cellW =
            (constraints.maxWidth - dayColW - gap - 11 * gap) / 12;
        final cellH =
            (constraints.maxHeight - headerH - gap - 30 * gap) / 31;
        return Listener(
          key: _gridKey,
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            if (state.realPens) {
              setState(() {
                _dragPos = e.position;
                _dragPen = state.selectedPen;
              });
              _paintAt(e.position);
            } else {
              _chipDownPos = e.position;
              _chipDownCell = _cellAt(e.position);
            }
          },
          onPointerMove: (e) {
            if (state.realPens && _dragPen != null) {
              setState(() => _dragPos = e.position);
              _paintAt(e.position);
            }
          },
          onPointerUp: (e) {
            if (state.realPens) {
              setState(() {
                _dragPos = null;
                _dragPen = null;
              });
              syncWidgets(state);
            } else {
              final down = _chipDownPos;
              final cell = _chipDownCell;
              _chipDownPos = null;
              _chipDownCell = null;
              if (down != null &&
                  cell != null &&
                  (e.position - down).distance < 12) {
                if (state.paintCell(cell.$1, cell.$2)) {
                  HapticFeedback.selectionClick();
                  setState(() {});
                  syncWidgets(state);
                }
              }
            }
          },
          onPointerCancel: (_) {
            if (state.realPens) {
              setState(() {
                _dragPos = null;
                _dragPen = null;
              });
            }
            _chipDownPos = null;
            _chipDownCell = null;
          },
          child: Column(
            children: [
              SizedBox(
                height: headerH,
                child: Row(
                  children: [
                    const SizedBox(width: dayColW + gap),
                    for (var m = 0; m < 12; m++) ...[
                      if (m > 0) const SizedBox(width: gap),
                      SizedBox(
                        width: cellW,
                        child: Text(
                          s.monthsShort[m],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: gap),
              for (var d = 1; d <= 31; d++) ...[
                if (d > 1) const SizedBox(height: gap),
                SizedBox(
                  height: cellH,
                  child: Row(
                    children: [
                      SizedBox(
                        width: dayColW,
                        child: Text(
                          '$d',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 9, color: scheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: gap),
                      for (var m = 0; m < 12; m++) ...[
                        if (m > 0) const SizedBox(width: gap),
                        _cell(m, d, dim[m], now, cellW, cellH, scheme),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _cell(int month, int day, int dim, DateTime now, double w, double h,
      ColorScheme scheme) {
    if (day > dim) {
      // يوم غير موجود: مقفول بخطوط مايلة.
      return SizedBox(
        width: w,
        height: h,
        child: CustomPaint(
          painter: _InvalidCellPainter(
              scheme.surfaceContainerHighest, scheme.outlineVariant),
        ),
      );
    }
    final color = state.cellColor(month, day);
    final isToday =
        state.year == now.year && month == now.month - 1 && day == now.day;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color ?? Colors.transparent,
        border: Border.all(
          color: isToday ? state.accent : (color ?? scheme.outlineVariant),
          width: isToday ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _penArea(ColorScheme scheme) {
    final page = state.currentPage;
    if (!state.realPens) {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < page.pens.length; i++)
            PenChip(
              pen: page.pens[i],
              lang: state.lang,
              selected: state.selectedPen == i,
              onTap: () => setState(() => state.selectedPen = i),
              onLongPress: () => _editPen(i),
            ),
          PenChip(
            pen: Pen(
                nameAr: s.eraser,
                nameEn: s.eraser,
                color: scheme.onSurfaceVariant),
            lang: state.lang,
            selected: state.eraserSelected,
            onTap: () => setState(() => state.selectedPen = -1),
            onLongPress: () {},
          ),
          IconButton.filledTonal(
            icon: const Icon(Icons.add),
            tooltip: s.addPen,
            onPressed: _addPen,
          ),
        ],
      );
    }
    // علبة الأقلام الحقيقية.
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < page.pens.length; i++)
              _trayPen(i, scheme),
            _trayEraser(scheme),
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: IconButton.filledTonal(
                icon: const Icon(Icons.add),
                tooltip: s.addPen,
                onPressed: _addPen,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _trayPen(int i, ColorScheme scheme) {
    final pen = state.currentPage.pens[i];
    final selected = state.selectedPen == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => state.selectedPen = i),
      onLongPress: () => _editPen(i),
      onPanStart: (d) {
        setState(() {
          state.selectedPen = i;
          _dragPen = i;
          _dragPos = d.globalPosition;
        });
        _paintAt(d.globalPosition);
      },
      onPanUpdate: (d) {
        setState(() => _dragPos = d.globalPosition);
        _paintAt(d.globalPosition);
      },
      onPanEnd: (_) {
        setState(() {
          _dragPos = null;
          _dragPen = null;
        });
        syncWidgets(state);
      },
      onPanCancel: () => setState(() {
        _dragPos = null;
        _dragPen = null;
      }),
      child: SizedBox(
        width: 52,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform:
              Matrix4.translationValues(0, selected ? -10 : 0, 0),
          child: RealPen(pen: pen, lang: state.lang, selected: selected),
        ),
      ),
    );
  }

  Widget _trayEraser(ColorScheme scheme) {
    final selected = state.eraserSelected;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => state.selectedPen = -1),
      onPanStart: (d) {
        setState(() {
          state.selectedPen = -1;
          _dragPen = -1;
          _dragPos = d.globalPosition;
        });
        _paintAt(d.globalPosition);
      },
      onPanUpdate: (d) {
        setState(() => _dragPos = d.globalPosition);
        _paintAt(d.globalPosition);
      },
      onPanEnd: (_) {
        setState(() {
          _dragPos = null;
          _dragPen = null;
        });
        syncWidgets(state);
      },
      onPanCancel: () => setState(() {
        _dragPos = null;
        _dragPen = null;
      }),
      child: SizedBox(
        width: 52,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform:
              Matrix4.translationValues(0, selected ? -10 : 0, 0),
          child: EraserBlock(label: s.eraser, selected: selected),
        ),
      ),
    );
  }

  /// القلم الطاير اللي بيتبع الصوبع ويميل، وسنّه عند نقطة اللمس.
  Widget _floatingPen() {
    final pos = _dragPos!;
    const scale = 1.15;
    const penHeight = 106.0 * scale;
    final child = _dragPen == -1
        ? const EraserBlock(scale: scale)
        : RealPen(
            pen: state.currentPage.pens[_dragPen!],
            lang: state.lang,
            scale: scale,
            showNameBelow: false,
          );
    return Positioned(
      left: pos.dx - 40,
      top: pos.dy - penHeight,
      width: 80,
      height: penHeight,
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Transform.rotate(
            angle: rtl ? -0.42 : 0.42,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _stats(ColorScheme scheme) {
    final page = state.currentPage;
    final parts = <InlineSpan>[];
    for (var i = 0; i < page.pens.length; i++) {
      final pen = page.pens[i];
      if (i > 0) parts.add(const TextSpan(text: ' - '));
      parts.add(TextSpan(text: '${pen.name(state.lang)} '));
      parts.add(TextSpan(
        text: '${state.penDays(pen)}',
        style: TextStyle(
            fontWeight: FontWeight.w800, color: scheme.onSurface),
      ));
      parts.add(TextSpan(text: ' ${s.days}'));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text.rich(
        TextSpan(children: parts),
        style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
      ),
    );
  }

  Widget _dots(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < state.pages.length; i++)
            GestureDetector(
              onTap: () => _goPage(i, dir: i > state.page ? 1 : -1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: state.page == i ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color:
                      state.page == i ? state.accent : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tabs(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          for (var i = 0; i < state.pages.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: Material(
                color: state.page == i
                    ? state.accent
                    : scheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                      color: state.page == i
                          ? state.accent
                          : scheme.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _goPage(i, dir: i > state.page ? 1 : -1),
                  onLongPress: () => _editPageName(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      state.pages[i].name(state.lang),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: state.page == i
                            ? (state.accent.computeLuminance() > 0.55
                                ? const Color(0xFF263238)
                                : Colors.white)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvalidCellPainter extends CustomPainter {
  _InvalidCellPainter(this.fill, this.border);
  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(3));
    canvas.drawRRect(rect, Paint()..color = fill.withValues(alpha: 0.55));
    canvas.save();
    canvas.clipRRect(rect);
    final stripe = Paint()
      ..color = border.withValues(alpha: 0.5)
      ..strokeWidth = 1.4;
    for (var x = -size.height; x < size.width; x += 5) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), stripe);
    }
    canvas.restore();
    canvas.drawRRect(
        rect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _InvalidCellPainter old) =>
      old.fill != fill || old.border != border;
}
