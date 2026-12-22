import 'package:selio/helpers/localizations/language.dart';
import 'package:dio/dio.dart';
import 'package:selio/helpers/extensions/string.dart';
import 'package:selio/helpers/services/alert_preferences_service.dart';
import 'package:selio/helpers/services/auth_services.dart';
import 'package:selio/helpers/services/biometric_service.dart';
import 'package:selio/helpers/remote/api_service.dart';
import 'package:selio/helpers/utils/app_snackbar.dart';
import 'package:selio/helpers/services/setting_service.dart';
import 'package:selio/helpers/services/realtime_service.dart';
import 'package:selio/helpers/storage/local_storage.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class SettingsController extends GetxController {
  RxBool isLoading = false.obs;

  /// Index de la langue choisie dans [Language.languages].
  final RxInt selectedLanguageIndex = 0.obs;

  /// Biométrie : appareil compatible (sinon la ligne est masquée) et état.
  final RxBool biometricSupported = false.obs;
  final RxBool biometricEnabled = false.obs;
  final RxBool biometricBusy = false.obs;

  /// Alertes push facultatives (gestionnaire). Affichées une fois chargées.
  final RxBool alertsLoaded = false.obs;
  final RxBool alertStock = true.obs;
  final RxBool alertCredits = true.obs;
  final RxBool alertSummary = true.obs;

  @override
  void onInit() {
    super.onInit();
    if (LocalStorage.getUserRole() == 'ADMIN') _loadAlerts();
    final code = LocalStorage.getLanguage();
    final index =
        Language.languages.indexWhere((l) => l.locale.languageCode == code);
    selectedLanguageIndex.value = index < 0 ? 0 : index;
    _loadBiometric();
  }

  Future<void> _loadAlerts() async {
    try {
      _applyAlerts(await AlertPreferencesService.get());
      alertsLoaded.value = true;
    } catch (_) {
      // Serveur pas à jour ou hors ligne : la section reste masquée.
    }
  }

  void _applyAlerts(AlertPreferences p) {
    alertStock.value = p.stock;
    alertCredits.value = p.credits;
    alertSummary.value = p.summary;
  }

  RxBool _alertFlag(String key) => switch (key) {
        'stock' => alertStock,
        'credits' => alertCredits,
        _ => alertSummary,
      };

  /// Applique le choix tout de suite, puis l'enregistre ; en cas d'échec on
  /// revient à l'état précédent pour que l'écran dise toujours vrai.
  Future<void> setAlert(String key, bool value) async {
    final flag = _alertFlag(key);
    final previous = flag.value;
    flag.value = value;
    try {
      _applyAlerts(await AlertPreferencesService.set(key, value));
    } catch (_) {
      flag.value = previous;
      appSnackbar(
          message: 'alerts_save_failed'.tr(),
          snackbarState: SnackbarState.warning);
    }
  }

  Future<void> _loadBiometric() async {
    biometricSupported.value =
        await BiometricService.status() != BiometricStatus.notSupported;
    biometricEnabled.value = await BiometricService.isReady();
  }

  /// Vérifie le mot de passe auprès du serveur sans toucher à la session.
  Future<bool> verifyPassword(String password) async {
    final username = LocalStorage.getLastUsername();
    if (username == null) return false;
    try {
      await APIService.postWithoutAth(
        path: '/auth/login',
        mapData: {'username': username, 'password': password},
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      return true;
    } on DioException {
      return false;
    }
  }

  /// Active (après confirmation biométrique) ou désactive la connexion
  /// biométrique. [password] n'est requis que pour l'activation.
  Future<void> setBiometric(bool enable, {String? password}) async {
    if (biometricBusy.value) return;
    biometricBusy.value = true;
    try {
      if (!enable) {
        await BiometricService.disable();
        biometricEnabled.value = false;
        appSnackbar(
            message: 'biometric_deactivated'.tr(),
            snackbarState: SnackbarState.info);
        return;
      }
      final ok = await BiometricService.authenticate(
          'biometric_reason_enable'.tr());
      if (!ok) return;
      await BiometricService.enable(
          LocalStorage.getLastUsername() ?? '', password ?? '');
      biometricEnabled.value = true;
      appSnackbar(
          message: 'biometric_activated'.tr(),
          snackbarState: SnackbarState.success);
    } finally {
      biometricBusy.value = false;
    }
  }

  // Future<void> onLogout() async {
  //   try {
  //     AuthService.isLoggedIn = false;
  //     final isLogout = await SettingService.userSignOut();
  //
  //     if (isLogout) {
  //       await LocalStorage.removeLoggedInUser();
  //       Get.offAndToNamed('/auth/login');
  //     }
  //   } catch (e, st) {
  //     log("Logout error: $e\n$st");
  //   } finally {
  //     isLoading(false);
  //   }
  // }

  Future<void> onLogout() async {
    try {
      // La révocation côté serveur est best-effort : la session locale est
      // nettoyée et l'utilisateur redirigé dans tous les cas.
      await SettingService.userSignOut();
    } finally {
      RealtimeService.instance.disconnect();
      AuthService.isLoggedIn = false;
      BiometricService.skipAutoPrompt = true;
      await LocalStorage.removeLoggedInUser();
      isLoading(false);
      Get.offAllNamed('/auth/login');
    }
  }
}
