import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models.dart';

Color _shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  final l = (hsl.lightness + amount).clamp(0.0, 1.0);
  return hsl.withLightness(l).toColor();
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width / 2, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _TipClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width * 0.72, 0)
    ..lineTo(size.width, size.height / 2)
    ..lineTo(size.width * 0.72, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// قلم تلوين حقيقي مرسوم: أستيكة فوق، حلقة معدن، جسم ملون مكتوب عليه
/// وظيفته، سن خشب ولبّ ملون تحت. السن هو نقطة التلوين.
class RealPen extends StatelessWidget {
  const RealPen({
    super.key,
    required this.pen,
    required this.lang,
    this.selected = false,
    this.scale = 1.0,
    this.showNameBelow = true,
  });

  final Pen pen;
  final String lang;
  final bool selected;
  final double scale;
  final bool showNameBelow;

  @override
  Widget build(BuildContext context) {
    final c = pen.color;
    final bodyW = 24.0 * scale;
    final labelColor =
        c.computeLuminance() > 0.55 ? const Color(0xFF263238) : Colors.white;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // الأستيكة
        Container(
          width: bodyW,
          height: 11 * scale,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter),
            borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ),
        // الحلقة المعدن
        Container(
          width: bodyW,
          height: 9 * scale,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [
              Color(0xFF90A4AE),
              Color(0xFFECEFF1),
              Color(0xFFB0BEC5),
              Color(0xFFECEFF1),
              Color(0xFF90A4AE),
            ]),
          ),
        ),
        // الجسم الملون وعليه اسم الوظيفة
        Container(
          width: bodyW,
          height: 62 * scale,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              _shade(c, -0.16),
              c,
              _shade(c, 0.16),
              c,
              _shade(c, -0.18),
            ], stops: const [0, 0.38, 0.55, 0.78, 1]),
          ),
          child: Center(
            child: Transform.rotate(
              angle: -math.pi / 2,
              child: OverflowBox(
                maxWidth: 62 * scale,
                child: SizedBox(
                width: 62 * scale,
                child: Text(
                  pen.name(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.w800,
                    color: labelColor,
                    shadows: const [
                      Shadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 1))
                    ],
                  ),
                ),
                ),
              ),
            ),
          ),
        ),
        // سن الخشب واللبّ الملون
        SizedBox(
          width: bodyW,
          height: 24 * scale,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              ClipPath(
                clipper: _TriangleClipper(),
                child: Container(
                  width: bodyW,
                  height: 24 * scale,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Color(0xFFDFAE72),
                      Color(0xFFF7DCB2),
                      Color(0xFFE0B57E),
                    ]),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: ClipPath(
                  clipper: _TriangleClipper(),
                  child: Container(
                      width: 9 * scale, height: 12 * scale, color: c),
                ),
              ),
            ],
          ),
        ),
        if (showNameBelow)
          Padding(
            padding: EdgeInsets.only(top: 4 * scale),
            child: Text(
              pen.name(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5 * scale,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// ممحاة حقيقية: بلوك بينك/لبني مايل شوية.
class EraserBlock extends StatelessWidget {
  const EraserBlock({super.key, this.scale = 1.0, this.label, this.selected = false});

  final double scale;
  final String? label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -0.12,
          child: Container(
            width: 30 * scale,
            height: 86 * scale,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF8BBD0), Color(0xFFF8BBD0), Color(0xFF90CAF9), Color(0xFF90CAF9)],
                stops: [0, 0.52, 0.52, 1],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8 * scale),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
              ],
            ),
          ),
        ),
        if (label != null)
          Padding(
            padding: EdgeInsets.only(top: 4 * scale),
            child: Text(
              label!,
              style: TextStyle(
                fontSize: 10.5 * scale,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// زرار قلم ملون (وضع الأزرار).
class PenChip extends StatelessWidget {
  const PenChip({
    super.key,
    required this.pen,
    required this.lang,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Pen pen;
  final String lang;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = pen.color;
    final fg = selected
        ? (c.computeLuminance() > 0.55 ? const Color(0xFF263238) : Colors.white)
        : Theme.of(context).colorScheme.onSurface;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      transform: Matrix4.translationValues(0, selected ? -3 : 0, 0),
      child: Material(
        color: selected ? c : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: c, width: 2)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipPath(
                  clipper: _TipClipper(),
                  child: Container(width: 20, height: 9, color: selected ? fg : c),
                ),
                const SizedBox(width: 6),
                Text(pen.name(lang),
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
