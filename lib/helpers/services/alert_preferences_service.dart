import 'package:selio/helpers/remote/api_service.dart';

/// Alertes push que le gestionnaire peut couper.
class AlertPreferences {
  final bool stock;
  final bool credits;
  final bool summary;
  const AlertPreferences(
      {required this.stock, required this.credits, required this.summary});

  factory AlertPreferences.fromJson(Map<String, dynamic> j) => AlertPreferences(
        stock: j['stock'] as bool? ?? true,
        credits: j['credits'] as bool? ?? true,
        summary: j['summary'] as bool? ?? true,
      );
}

class AlertPreferencesService {
  static const _json = <String, dynamic>{
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<AlertPreferences> get() async {
    final r = await APIService.get(path: '/alert-preferences');
    return AlertPreferences.fromJson(r.data!);
  }

  /// [key] : `stock`, `credits` ou `summary`. Renvoie l'état enregistré.
  static Future<AlertPreferences> set(String key, bool value) async {
    final r = await APIService.patch(
        path: '/alert-preferences', mapData: {key: value}, headers: _json);
    return AlertPreferences.fromJson(r.data!);
  }
}
