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
    // Écrans secondaires.
    Get.offAllNamed('/dashboard', arguments: {'tab': 4});
    await wait(t, 2);
    for (final entry in {'Rapport': '07_rapport', 'archiv': '11_archives', 'Historique': '06_historique'}.entries) {
      final f = find.textContaining(entry.key);
      if (f.evaluate().isNotEmpty) {
        await t.tap(f.first, warnIfMissed: false);
        await wait(t, 3);
        await shot(t, entry.value);
        Get.back();
        await wait(t, 1);
      }
    }
    Get.offAllNamed('/dashboard', arguments: {'tab': 1});
    await wait(t, 3);
    await t.tap(find.text('Biscuits au beurre').first, warnIfMissed: false);
    await wait(t, 3);
    await shot(t, '12_formulaire_produit');
    Get.back();
    await wait(t, 1);
    Get.offAllNamed('/dashboard', arguments: {'tab': 3});
    await wait(t, 3);
    await t.tap(find.text('Awa Kaboré').first, warnIfMissed: false);
    await wait(t, 3);
    await shot(t, '13_employe');
    Get.back();
    await wait(t, 1);
    Get.toNamed('/sales-history');
    await wait(t, 3);
    await t.tap(find.textContaining('VENTE-').first, warnIfMissed: false);
    await wait(t, 3);
    await shot(t, '14_detail_vente');
    Get.offAllNamed('/dashboard', arguments: {'tab': 0});
    await wait(t, 3);
    await t.tap(find.byIcon(Icons.unfold_more).first, warnIfMissed: false);
    await wait(t, 2);
    await shot(t, '15_boutiques');
  });
}
