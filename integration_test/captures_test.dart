// Captures des écrans principaux (gestionnaire) pour contrôler le design.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:foodly/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Future<void> wait(WidgetTester t, double s) async {
    for (var i = 0; i < (s * 10).round(); i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String n) async {
    await wait(t, 1.2);
    final rb = find.byType(RepaintBoundary).first.evaluate().first.renderObject as RenderRepaintBoundary;
    final img = await rb.toImage(pixelRatio: 2);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    const dir = String.fromEnvironment('OUT', defaultValue: '/private/tmp/claude-501/s/462529649718/scratchpad/gb0');
    File('$dir/$n.png').writeAsBytesSync(png!.buffer.asUint8List());
  }

  testWidgets('captures', timeout: const Timeout(Duration(minutes: 10)), (t) async {
    app.main();
    await wait(t, 6);
    if (find.text('Passer').evaluate().isNotEmpty) {
      await shot(t, '0a_onboarding');
      await t.tap(find.text('Passer'));
      await wait(t, 2.5);
    }
    await shot(t, '00_login');
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'gestionnaire1');
    await t.enterText(fields.at(1), 'Gestion123!');
    FocusManager.instance.primaryFocus?.unfocus();
    await wait(t, 0.8);
    await t.tap(find.text('Se connecter').first);
    await wait(t, 6);
    await shot(t, '01_accueil');
    final names = ['02_produits', '03_vente', '04_employes', '05_reglages'];
    for (var i = 0; i < names.length; i++) {
      Get.offAllNamed('/dashboard', arguments: {'tab': i + 1});
      await wait(t, 3);
      await shot(t, names[i]);
    }
    Get.offAllNamed('/dashboard', arguments: {'tab': 5});
    await wait(t, 2);
    await t.tap(find.byWidgetPredicate((w) => w is CupertinoSwitch || w is Switch).first);
    await wait(t, 2);
    await shot(t, '08_reglages_sombre');
    for (final e in {0: '09_accueil_sombre', 1: '10_produits_sombre'}.entries) {
      Get.offAllNamed('/dashboard', arguments: {'tab': e.key});
      await wait(t, 3);
      await shot(t, e.value);
    }
    Get.offAllNamed('/dashboard', arguments: {'tab': 5});
    await wait(t, 2);
    await t.tap(find.byWidgetPredicate((w) => w is CupertinoSwitch || w is Switch).first);
    await wait(t, 2);
    for (final entry in {'Historique des ventes': '06_historique', 'Rapport du jour': '07_rapport'}.entries) {
      final f = find.textContaining(entry.key.split(' ').first);
      if (f.evaluate().isNotEmpty) {
        await t.tap(f.first, warnIfMissed: false);
        await wait(t, 3);
        await shot(t, entry.value);
        Get.back();
        await wait(t, 1);
      }
    }
  });
}
