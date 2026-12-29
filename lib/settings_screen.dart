import 'package:flutter/material.dart';

import 'models.dart';
import 'strings.dart';
import 'updater.dart';

/// شاشة إعدادات الترس: اسم التطبيق كبير فوق، اللغة، شكل الأقلام،
/// المظهر وايت/دارك، تبديل الصفحات بالتمرير، ولون التطبيق من لوحة ألوان.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.state, required this.onChanged});

  final AppState state;
  final VoidCallback onChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checking = false;

  AppState get state => widget.state;

  void _apply(void Function() fn) {
    state.update(fn);
    widget.onChanged();
    setState(() {});
  }

  Future<void> _checkUpdate() async {
    final s = S(state.lang);
    setState(() => _checking = true);
    try {
      final info = await checkForUpdate();
      if (!mounted) return;
      if (info == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.upToDate)));
        return;
      }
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
      if (!mounted) return;
      final cancelToken = UpdateCancelToken();
      final progress = ValueNotifier<UpdateProgress?>(null);
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(s.downloading),
          content: ValueListenableBuilder<UpdateProgress?>(
            valueListenable: progress,
            builder: (_, p, __) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: p?.fraction),
                const SizedBox(height: 12),
                Text(p?.label ?? ''),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                cancelToken.cancel();
                Navigator.pop(ctx);
              },
              child: Text(s.cancel),
            ),
          ],
        ),
      );
      try {
        await downloadAndInstall(info,
            onProgress: (p) => progress.value = p, cancelToken: cancelToken);
      } on UpdateCancelled {
        // المستخدم لغى بنفسه.
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.toString())));
        }
      } finally {
        if (mounted) Navigator.of(context, rootNavigator: true).maybePop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Widget _card(String label, Widget child) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _segmented<T>(
      List<(T, String)> options, T value, void Function(T) onPick) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        segments: options
            .map((o) => ButtonSegment<T>(value: o.$1, label: Text(o.$2)))
            .toList(),
        selected: {value},
        onSelectionChanged: (sel) => onPick(sel.first),
        showSelectedIcon: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(state.lang);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // اسم التطبيق كبير فوق في صفحة الترس.
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: s.en ? 'Color ' : 'لوّن '),
                TextSpan(
                    text: s.en ? 'Your Day' : 'يومك',
                    style: TextStyle(color: state.accent)),
              ]),
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
            ),
          ),
          _card(
            s.language,
            _segmented<String>(
              [('ar', 'عربي'), ('en', 'English')],
              state.lang,
              (v) => _apply(() => state.lang = v),
            ),
          ),
          _card(
            s.penStyle,
            _segmented<bool>(
              [(false, s.chipPens), (true, s.realPens)],
              state.realPens,
              (v) => _apply(() => state.realPens = v),
            ),
          ),
          _card(
            s.appearance,
            _segmented<bool>(
              [(false, s.light), (true, s.dark)],
              state.dark,
              (v) => _apply(() => state.dark = v),
            ),
          ),
          _card(
            s.swipePages,
            _segmented<bool>(
              [(true, s.on), (false, s.off)],
              state.swipe,
              (v) => _apply(() => state.swipe = v),
            ),
          ),
          _card(
            s.appColor,
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final c in accentPalette)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _apply(() => state.accent = c),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outlineVariant, width: 2),
                        boxShadow: state.accent == c
                            ? [
                                BoxShadow(
                                    color: scheme.onSurface,
                                    spreadRadius: 2,
                                    blurRadius: 0)
                              ]
                            : null,
                      ),
                      child: state.accent == c
                          ? Icon(Icons.check,
                              size: 18,
                              color: c.computeLuminance() > 0.55
                                  ? const Color(0xFF263238)
                                  : Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          _card(
            '${s.version} $appVersion',
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _checking ? null : _checkUpdate,
                icon: _checking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.system_update_alt),
                label: Text(s.checkUpdate),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              s.savedNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
