import 'package:flutter/material.dart';

/// Palette des écrans GesBoutik, claire ou sombre selon le thème actif.
/// Toujours lue via le `context` (`context.gb`) pour que les écrans se
/// reconstruisent quand l'utilisateur change d'apparence.
class GbColors {
  final bool isDark;

  /// Fond des pages.
  final Color background;

  /// Cartes, barres, feuilles modales.
  final Color surface;

  /// Contour et séparateurs.
  final Color border;

  /// Fond des champs de saisie et blocs discrets.
  final Color fill;

  /// Squelettes de chargement.
  final Color skeleton;

  /// Texte principal et secondaire.
  final Color text;
  final Color subtext;

  const GbColors._({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.border,
    required this.fill,
    required this.skeleton,
    required this.text,
    required this.subtext,
  });

  static const _dark = GbColors._(
    isDark: true,
    background: Color(0xff0E1210),
    surface: Color(0xff171C19),
    border: Color(0xff26302B),
    fill: Color(0xff1F2622),
    skeleton: Color(0xff26302B),
    text: Color(0xffEAF1ED),
    subtext: Color(0xff94A39B),
  );

  static final _light = GbColors._(
    isDark: false,
    background: const Color(0xffF4F7F5),
    surface: Colors.white,
    border: const Color(0xffE5EBE7),
    fill: const Color(0xffEFF3F1),
    skeleton: const Color(0xffDDE5E0),
    text: const Color(0xff10201A),
    subtext: const Color(0xff66756D),
  );

  static GbColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// Vert de marque et sa version profonde (dégradés, bandeaux).
  static const Color brand = Color(0xff16A34A);
  static const Color brandDeep = Color(0xff0B6B3A);
  static const Color brandDarkest = Color(0xff064E2B);

  /// Dégradé signature : cartes d'en-tête, bouton central, avatars.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff1DB954), Color(0xff0B6B3A)],
  );

  /// Couleurs d'état (stock, crédit, erreurs).
  static const Color warning = Color(0xffF59E0B);
  static const Color danger = Color(0xffEF4444);

  /// Ombre douce des cartes (absente en sombre, où le contraste suffit).
  List<BoxShadow> get shadow => isDark
      ? const []
      : [
          BoxShadow(
            color: const Color(0xff0B3D24).withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ];

  /// Rayon commun des cartes.
  static const double radius = 20;
}

extension GbThemeContext on BuildContext {
  GbColors get gb => GbColors.of(this);
}
