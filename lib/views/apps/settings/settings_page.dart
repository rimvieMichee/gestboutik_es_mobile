import 'package:selio/views/apps/shops/shop_switcher_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' hide Trans;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:selio/controller/apps/settings/settings_controller.dart';
import 'package:selio/helpers/extensions/string.dart';
import 'package:selio/helpers/localizations/language.dart';
import 'package:selio/helpers/services/biometric_service.dart';
import 'package:selio/helpers/storage/local_storage.dart';
import 'package:selio/helpers/theme/app_notifier.dart';
import 'package:selio/helpers/theme/app_theme.dart';
import 'package:selio/helpers/utils/app_snackbar.dart';
import 'package:selio/views/apps/settings/widget/biometric_sheet.dart';
import 'package:selio/views/apps/settings/widget/logout_bottom_sheet.dart';
import 'package:selio/views/apps/settings/widget/password_sheet.dart';
import 'package:selio/views/apps/settings/widget/phone_sheet.dart';
import 'package:selio/widgets/gesboutik/gb_app_bar.dart';
import 'package:selio/widgets/gesboutik/gb_colors.dart';
import 'package:selio/widgets/gesboutik/gb_staggered_item.dart';

/// Paramètres : en-tête (avatar, nom, rôle) puis une seule carte qui regroupe
/// toutes les lignes, séparées par de fins traits : icône, titre, sous-titre
/// et chevron ou interrupteur.
class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});

  final controller = Get.put(SettingsController());

  bool get _isManager => LocalStorage.getUserRole() == 'ADMIN';

  String get _roleLabel {
    switch (LocalStorage.getUserRole()) {
      case 'SUPER_ADMIN':
        return 'role_technician'.tr();
      case 'ADMIN':
        return 'role_manager'.tr();
      case 'EMPLOYEE':
        return 'role_employee'.tr();
      default:
        return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppNotifier>(
      builder: (_, __, ___) {
        final c = GbColors.of(context);
        return Scaffold(
          backgroundColor: c.background,
          appBar: gbAppBar(title: 'settings_title'.tr(), showBack: false),
          body: Obx(() => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
                  children: [
                    GbStaggeredItem(index: 0, child: _header(c)),
                    SizedBox(height: 22.h),
                    ..._sections(context, c),
                  ],
                )),
        );
      },
    );
  }

  // ---------------------------------------------------------------- en-tête

  /// Carte de profil en dégradé : avatar, nom, rôle et boutique.
  Widget _header(GbColors c) {
    final name = LocalStorage.getUserName() ?? '';
    final boutique = LocalStorage.getBoutiqueName() ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: GbColors.brandGradient,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: GbColors.brandDeep.withOpacity(0.25),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30.w,
            top: -40.h,
            child: Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.10)),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(18.w),
            child: Row(
              children: [
                Container(
                  width: 62.w,
                  height: 62.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Text(initial,
                      style: TextStyle(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w800,
                          color: GbColors.brandDeep)),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.isNotEmpty ? name : _roleLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 4.h,
                        children: [
                          _pill(_roleLabel),
                          if (boutique.isNotEmpty) _pill(boutique),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) => Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.20),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      );

  // ---------------------------------------------------------------- sections

  List<Widget> _sections(BuildContext context, GbColors c) {
    final language =
        Language.getLanguageFromCode(LocalStorage.getLanguage() ?? 'fr')
            .languageName;
    final dark = LocalStorage.getThemeMode() == ThemeMode.dark;
    final groups = <(String, List<Widget>)>[
      (
        'settings_preferences'.tr(),
        [
          if (LocalStorage.isMultiShop)
            _tile(c,
                icon: LucideIcons.store,
                title: 'shops_title'.tr(),
                subtitle:
                    '${LocalStorage.getBoutiqueName() ?? ''} · ${'shops_count'.trp({
                      'n': '${LocalStorage.getShopCount()}'
                    })}',
                onTap: () => showShopSwitcher(context)),
          // Mode sombre : un simple interrupteur, comme dans Moni.
          _tile(c,
              icon: dark ? LucideIcons.moon : LucideIcons.sun,
              title: 'dark_mode'.tr(),
              trailing: Switch.adaptive(
                value: dark,
                activeColor: AppTheme.theme.colorScheme.primary,
                onChanged: (v) => _setDark(context, v),
              ),
              onTap: () => _setDark(context, !dark)),
          _tile(c,
              icon: LucideIcons.globe,
              title: 'language'.tr(),
              subtitle: language,
              onTap: () => Get.toNamed('/selectLanguageScreen')),
          if (controller.biometricSupported.value) _biometricTile(context, c),
        ]
      ),
      if (_isManager && controller.alertsLoaded.value)
        (
          'settings_notifications'.tr(),
          [
            _alertTile(c,
                icon: LucideIcons.packageX,
                title: 'alert_stock'.tr(),
                subtitle: 'alert_stock_desc'.tr(),
                flag: controller.alertStock,
                key: 'stock'),
            _alertTile(c,
                icon: LucideIcons.creditCard,
                title: 'alert_credits'.tr(),
                subtitle: 'alert_credits_desc'.tr(),
                flag: controller.alertCredits,
                key: 'credits'),
            _alertTile(c,
                icon: LucideIcons.barChart3,
                title: 'alert_summary'.tr(),
                subtitle: 'alert_summary_desc'.tr(),
                flag: controller.alertSummary,
                key: 'summary'),
            Padding(
              padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
              child: Text('alerts_always_note'.tr(),
                  style: TextStyle(fontSize: 12.sp, color: c.subtext)),
            ),
          ]
        ),
      (
        'settings_activity'.tr(),
        [
          _tile(c,
              icon: LucideIcons.history,
              title: 'sales_history'.tr(),
              subtitle: (_isManager ? 'whole_shop' : 'dash_my_sales').tr(),
              onTap: () => Get.toNamed('/sales-history')),
          if (_isManager) ...[
            _tile(c,
                icon: LucideIcons.fileText,
                title: 'daily_report'.tr(),
                subtitle: 'download_pdf'.tr(),
                onTap: () => Get.toNamed('/daily-report')),
            _tile(c,
                icon: LucideIcons.archive,
                title: 'archived_products'.tr(),
                subtitle: 'archive_set_aside'.tr(),
                onTap: () => Get.toNamed('/archived-products')),
          ],
        ]
      ),
      (
        'settings_account'.tr(),
        [
          if (_isManager) ...[
            _tile(c,
                icon: LucideIcons.phone,
                title: 'my_phone'.tr(),
                subtitle: 'phone_sheet_desc'.tr(),
                onTap: () => showPhoneSheet(context)),
            _tile(c,
                icon: LucideIcons.keyRound,
                title: 'change_password'.tr(),
                subtitle: 'change_password_hint'.tr(),
                onTap: () => showPasswordSheet(context)),
          ],
          _tile(c,
              icon: LucideIcons.logOut,
              title: 'logout'.tr(),
              danger: true,
              onTap: () => _confirmLogout(context)),
        ]
      ),
    ];
    var index = 1;
    return [
      for (final g in groups)
        GbStaggeredItem(
          index: index++,
          child: Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 6.w, bottom: 8.h),
                  child: Text(g.$1.toUpperCase(),
                      style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: c.subtext)),
                ),
                _card(c, g.$2),
              ],
            ),
          ),
        ),
    ];
  }

  Future<void> _setDark(BuildContext context, bool dark) async {
    await LocalStorage.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
    if (context.mounted) {
      Provider.of<AppNotifier>(context, listen: false).changeTheme();
    }
  }

  Widget _card(GbColors c, List<Widget> tiles) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: c.border),
        boxShadow: c.shadow,
      ),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
            tiles[i],
          ],
        ],
      ),
    );
  }

  /// Ligne type : pastille d'icône, titre, sous-titre, puis chevron ou [trailing].
  Widget _tile(
    GbColors c, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    bool danger = false,
    VoidCallback? onTap,
  }) {
    final primary = AppTheme.theme.colorScheme.primary;
    final tint = danger ? GbColors.danger : primary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: tint.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, size: 19.sp, color: tint),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: danger ? GbColors.danger : c.text)),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.sp, color: c.subtext)),
                  ],
                ],
              ),
            ),
            trailing ??
                (danger
                    ? const SizedBox.shrink()
                    : Icon(LucideIcons.chevronRight,
                        size: 18.sp, color: c.subtext)),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ alertes push

  Widget _alertTile(
    GbColors c, {
    required IconData icon,
    required String title,
    required String subtitle,
    required RxBool flag,
    required String key,
  }) {
    return _tile(
      c,
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch.adaptive(
        value: flag.value,
        activeColor: AppTheme.theme.colorScheme.primary,
        onChanged: (v) => controller.setAlert(key, v),
      ),
      onTap: () => controller.setAlert(key, !flag.value),
    );
  }

  // --------------------------------------------------------------- biométrie

  /// Connexion par empreinte / Face ID : interrupteur. L'activer demande le
  /// mot de passe (stocké de façon sécurisée) puis une confirmation biométrique.
  Widget _biometricTile(BuildContext context, GbColors c) {
    final primary = AppTheme.theme.colorScheme.primary;
    final enabled = controller.biometricEnabled.value;
    return _tile(
      c,
      icon: BiometricService.isIOS
          ? Icons.face_unlock_outlined
          : Icons.fingerprint,
      title: 'biometric_login'.tr(),
      subtitle: (enabled ? 'biometric_enabled' : 'biometric_disabled').tr(),
      trailing: Switch.adaptive(
        value: enabled,
        activeColor: primary,
        onChanged: controller.biometricBusy.value
            ? null
            : (v) => _toggleBiometric(context, v),
      ),
      onTap: () => _toggleBiometric(context, !enabled),
    );
  }

  Future<void> _toggleBiometric(BuildContext context, bool enable) async {
    if (!enable) {
      await controller.setBiometric(false);
      return;
    }
    final status = await BiometricService.status();
    if (status != BiometricStatus.available) {
      appSnackbar(
        heading: 'biometric_unavailable'.tr(),
        message: (status == BiometricStatus.notEnrolled
                ? 'biometric_not_enrolled'
                : 'biometric_not_supported')
            .tr(),
        snackbarState: SnackbarState.warning,
      );
      return;
    }
    if (!context.mounted) return;
    final password = await showBiometricPasswordSheet(context,
        verify: controller.verifyPassword);
    if (password == null) return;
    await controller.setBiometric(true, password: password);
  }

  // ------------------------------------------------------------- déconnexion

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (_) => LogoutDeleteBottomSheet(
        title: 'logout'.tr(),
        subTitle: 'are_you_sure_you_want_to_logout'.tr(),
      ),
    );
    if (confirmed == true) {
      controller.isLoading(true);
      await controller.onLogout();
    }
  }
}
