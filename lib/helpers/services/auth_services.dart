import 'package:selio/helpers/services/biometric_service.dart';
import 'package:selio/helpers/remote/api_service.dart';
import 'package:selio/helpers/services/push_service.dart';
import 'package:selio/helpers/services/realtime_service.dart';
import 'package:selio/helpers/services/shop_badge_service.dart';
import 'package:selio/helpers/storage/local_storage.dart';
import 'package:selio/models/user_model.dart';

const _jsonHeaders = <String, dynamic>{
  'Content-Type': 'application/json',
  'Accept': 'application/json',
};

class AuthService {
  static bool isLoggedIn = false;

  static Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final response = await APIService.postWithoutAth(
      path: '/auth/login',
      mapData: {'username': username, 'password': password},
      headers: _jsonHeaders,
    );

    final data = response.data!;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

    await LocalStorage.setAuthToken(data['accessToken'] as String);
    await LocalStorage.setRefreshToken(data['refreshToken'] as String);
    await LocalStorage.setUserID(user.id);
    await LocalStorage.setFirstName(user.prenom);
    await LocalStorage.setLastName(user.nom);
    await LocalStorage.setUserName(user.nomComplet);
    await LocalStorage.setUserRole(user.role);
    if (user.boutiqueId != null) {
      await LocalStorage.setBoutiqueId(user.boutiqueId!);
    }
    if (user.boutique != null) {
      await LocalStorage.setBoutiqueName(user.boutique!.nom);
    }
    await LocalStorage.setShopCount(user.boutiques.length);

    isLoggedIn = true;
    RealtimeService.instance.connect();
    // Notifications push : sans attendre, et sans jamais bloquer la connexion.
    PushService.registerDevice();
    return user;
  }

  static Future<void> switchBoutique(String boutiqueId) async {
    final response = await APIService.post(
      path: '/auth/switch-boutique',
      mapData: {
        'boutiqueId': boutiqueId,
        'refreshToken': LocalStorage.getRefreshToken(),
      },
      headers: _jsonHeaders,
    );
    final data = response.data!;
    final boutique = data['boutique'] as Map<String, dynamic>;
    await LocalStorage.setAuthToken(data['accessToken'] as String);
    await LocalStorage.setRefreshToken(data['refreshToken'] as String);
    await LocalStorage.setBoutiqueId(boutique['id'] as String);
    await LocalStorage.setBoutiqueName(boutique['nom'] as String);
    await LocalStorage.setShopCount((data['boutiques'] as List).length);
    RealtimeService.instance.disconnect();
    RealtimeService.instance.connect();
  }

  /// Change le mot de passe du compte connecté. Le coffre de la connexion
  /// biométrique est mis à jour pour qu'elle continue de fonctionner.
  static Future<void> changePassword(String current, String next) async {
    await APIService.post(
      path: '/auth/change-password',
      mapData: {
        'currentPassword': current,
        'newPassword': next,
        'refreshToken': LocalStorage.getRefreshToken(),
      },
      headers: _jsonHeaders,
    );
    await BiometricService.updateStoredPassword(next);
  }

  static Future<void> logout() async {
    ShopBadgeService.reset();
    await PushService.unregisterDevice();
    final refreshToken = LocalStorage.getRefreshToken();
    if (refreshToken != null) {
      try {
        await APIService.post(
          path: '/auth/logout',
          mapData: {'refreshToken': refreshToken},
          headers: _jsonHeaders,
        );
      } catch (_) {
        // Best-effort : la session locale est nettoyée dans tous les cas.
      }
    }
    RealtimeService.instance.disconnect();
    isLoggedIn = false;
    await LocalStorage.removeLoggedInUser();
  }
}
