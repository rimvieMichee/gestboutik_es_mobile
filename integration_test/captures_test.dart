// Captures des écrans principaux (gestionnaire) pour contrôler le design.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:foodly/main.dart' as app;
import 'package:foodly/models/product_model.dart';
import 'package:foodly/models/sale_model.dart';
import 'package:foodly/views/apps/sales/sale_confirmation_screen.dart';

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
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -520));
    await wait(t, 1);
    await shot(t, '01b_accueil_bas');
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, 900));
    await wait(t, 1);
    final names = ['02_produits', '03_vente', '04_employes', '05_reglages'];
    for (var i = 0; i < names.length; i++) {
      Get.offAllNamed('/dashboard', arguments: {'tab': i + 1});
      await wait(t, 3);
      await shot(t, names[i]);
      if (i == 1) {
        // Vente en cours : trois produits dans le panier.
        for (final k in [0, 1, 3]) {
          final add = find.byIcon(LucideIcons.plus);
          if (add.evaluate().length > k) await t.tap(add.at(k), warnIfMissed: false);
          await wait(t, 0.6);
        }
        await shot(t, '03b_vente_panier');
      }
    }
    // Mode sombre.
    Get.offAllNamed('/dashboard', arguments: {'tab': 4});
    await wait(t, 2);
    await t.tap(find.byWidgetPredicate((w) => w is CupertinoSwitch || w is Switch).first);
    await wait(t, 2);
    await shot(t, '08_reglages_sombre');
    for (final e in {0: '09_accueil_sombre', 1: '10_produits_sombre'}.entries) {
      Get.offAllNamed('/dashboard', arguments: {'tab': e.key});
      await wait(t, 3);
      await shot(t, e.value);
    }
    Get.offAllNamed('/dashboard', arguments: {'tab': 4});
    await wait(t, 2);
    await t.tap(find.byWidgetPredicate((w) => w is CupertinoSwitch || w is Switch).first);
    await wait(t, 2);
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
    await t.tap(find.textContaining('Mangoustan').first, warnIfMissed: false);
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
    await t.tap(find.byIcon(LucideIcons.chevronsUpDown).first, warnIfMissed: false);
    await wait(t, 3);
    await shot(t, '15_boutiques');
    Get.offAllNamed('/dashboard', arguments: {'tab': 0});
    await wait(t, 2);
    final p1 = ProductModel(id: 'p', nom: 'Café soluble 200 g', prixVente: 2200, quantiteDisponible: 5, seuilAlerte: 1, statut: 'ACTIVE', boutiqueId: 'b');
    final p2 = ProductModel(id: 'q', nom: 'Sucre en poudre 1 kg', prixVente: 900, quantiteDisponible: 5, seuilAlerte: 1, statut: 'ACTIVE', boutiqueId: 'b');
    for (final credit in [false, true]) {
      Get.to(() => SaleConfirmationScreen(
            sale: SaleModel(
              id: 's', numeroVente: 'VENTE-000015', date: DateTime.now().toIso8601String(), montantTotal: 4900, statut: 'COMPLETED',
              isCredit: credit, clientNom: credit ? 'Awa Zongo' : null,
              items: [
                SaleItemModel(id: '1', quantite: 1, prixUnitaire: 2200, sousTotal: 2200, product: p1),
                SaleItemModel(id: '2', quantite: 3, prixUnitaire: 900, sousTotal: 2700, product: p2),
              ],
            ),
          ));
      await wait(t, 3);
      await shot(t, credit ? '16_confirmation_credit' : '16_confirmation');
      Get.back();
      await wait(t, 1);
    }
  });
}
