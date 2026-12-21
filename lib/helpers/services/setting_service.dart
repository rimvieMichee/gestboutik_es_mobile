import 'package:dio/dio.dart';
import 'package:selio/helpers/remote/api_service.dart';
import 'package:selio/helpers/services/push_service.dart';
import 'package:selio/helpers/storage/local_storage.dart';

class SettingService {
  /// Révoque le refresh token courant côté serveur. Best-effort : la
  /// déconnexion locale (côté appelant) ne dépend pas de son résultat.
  static Future<bool> userSignOut() async {
    await PushService.unregisterDevice();
    try {
      final refreshToken = LocalStorage.getRefreshToken();
      if (refreshToken == null) return true;

      final response = await APIService.post(
        path: '/auth/logout',
        mapData: {'refreshToken': refreshToken},
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      );
      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }
}
