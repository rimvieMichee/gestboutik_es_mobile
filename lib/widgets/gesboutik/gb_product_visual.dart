import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visuel d'un produit sans photo : dégradé doux dont la teinte dépend du nom
/// (un même produit garde toujours la même couleur), avec ses initiales et un
/// motif discret. Remplace l'ancien carré vert avec une icône de colis.
class GbProductVisual extends StatelessWidget {
  final String name;
  final double? fontSize;

  const GbProductVisual({super.key, required this.name, this.fontSize});

  static const _hues = <double>[152, 172, 198, 24, 340, 262, 44, 210];

  static String initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && RegExp(r'^[A-Za-zÀ-ÿ]').hasMatch(w))
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final w = words.first;
      return w.substring(0, w.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final h = _hues[name.codeUnits.fold<int>(0, (a, b) => a + b) % _hues.length];
    final a = HSLColor.fromAHSL(1, h, dark ? 0.35 : 0.55, dark ? 0.24 : 0.90)
        .toColor();
    final b = HSLColor.fromAHSL(1, (h + 18) % 360, dark ? 0.40 : 0.60,
            dark ? 0.30 : 0.80)
        .toColor();
    final ink = HSLColor.fromAHSL(1, h, 0.55, dark ? 0.78 : 0.30).toColor();
    return LayoutBuilder(builder: (context, box) {
      final s = fontSize ?? (box.biggest.shortestSide * 0.34).clamp(16.0, 40.0);
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [a, b],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -box.biggest.shortestSide * 0.18,
              bottom: -box.biggest.shortestSide * 0.22,
              child: Container(
                width: box.biggest.shortestSide * 0.7,
                height: box.biggest.shortestSide * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(dark ? 0.06 : 0.35),
                ),
              ),
            ),
            Center(
              child: Text(
                initials(name),
                style: GoogleFonts.poppins(
                  fontSize: s,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
