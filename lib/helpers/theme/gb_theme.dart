import 'package:flutter/material.dart';
import 'package:foodly/helpers/theme/app_style.dart' as legacy;

/// Thème Material de GesBoutik, clair et sombre : même vert de marque, mêmes
/// boutons, champs, puces, boîtes de dialogue et feuilles modales dans les deux
/// modes. Se superpose aux thèmes hérités du modèle de départ (couleur primaire
/// bleue) pour que les composants Material par défaut aient la bonne apparence.
class GbTheme {
  GbTheme._();

  static const Color brand = Color(0xff16A34A);

  static ThemeData light() => _build(legacy.AppTheme.lightTheme, dark: false);
  static ThemeData dark() => _build(legacy.AppTheme.darkTheme, dark: true);

  static ThemeData _build(ThemeData base, {required bool dark}) {
    final background = dark ? const Color(0xff0E1210) : const Color(0xffF4F7F5);
    final surface = dark ? const Color(0xff171C19) : Colors.white;
    final border = dark ? const Color(0xff26302B) : const Color(0xffE5EBE7);
    final fill = dark ? const Color(0xff1F2622) : const Color(0xffEFF3F1);
    final text = dark ? const Color(0xffEAF1ED) : const Color(0xff10201A);
    final subtext = dark ? const Color(0xff94A39B) : const Color(0xff66756D);
    final disabled = dark ? const Color(0xff2F3833) : const Color(0xffD5DDD8);

    final scheme = base.colorScheme.copyWith(
      primary: brand,
      onPrimary: Colors.white,
      secondary: brand,
      onSecondary: Colors.white,
      surface: surface,
      onSurface: text,
      surfaceTint: Colors.transparent,
      outline: border,
    );

    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    const buttonText = TextStyle(fontWeight: FontWeight.w700, fontSize: 15);

    return base.copyWith(
      colorScheme: scheme,
      primaryColor: brand,
      scaffoldBackgroundColor: background,
      dividerColor: border,
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: brand,
        selectionColor: brand.withOpacity(0.3),
        selectionHandleColor: brand,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          disabledBackgroundColor: disabled,
          disabledForegroundColor: subtext,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          disabledBackgroundColor: disabled,
          disabledForegroundColor: subtext,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: border),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brand,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: brand,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: brand, width: 1.6)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffEF4444))),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffEF4444), width: 1.6)),
        hintStyle: TextStyle(color: subtext),
        labelStyle: TextStyle(color: subtext),
        floatingLabelStyle: TextStyle(color: brand),
        prefixIconColor: subtext,
        suffixIconColor: subtext,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: brand,
        shape: const StadiumBorder(),
        side: BorderSide(color: border),
        labelStyle: TextStyle(color: text),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: text, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: brand),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? brand : null,
        ),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStatePropertyAll(brand)),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? brand : null,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
    );
  }
}
