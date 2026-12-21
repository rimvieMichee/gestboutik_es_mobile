import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:selio/helpers/remote/api_service.dart';
import 'package:selio/helpers/remote/local_notification.dart';
import 'package:selio/helpers/storage/local_storage.dart';

const _jsonHeaders = <String, dynamic>{
  'Content-Type': 'application/json',
  'Accept': 'application/json',
};

/// Notifications push (Firebase Cloud Messaging) envoyées par le technicien.
///
/// Tout est « au mieux » : si Firebase n'est pas configuré dans l'application
/// (google-services.json / GoogleService-Info.plist absents), l'application
/// fonctionne normalement, sans notifications push.
class PushService {
  static bool _ready = false;
  static String? _registeredToken;

  /// À appeler une fois au démarrage.
  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      debugPrint('Push désactivé : Firebase non configuré ($e)');
      return;
    }

    // Application ouverte : FCM n'affiche rien, on montre la notification nous-mêmes.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      LocalNotification().showNotification(n.title, n.body, message.data['type']);
    });

    // Le jeton peut changer (réinstallation, restauration) : on le renvoie.
    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      if (LocalStorage.getAuthToken() != null) _send(token);
    });

    // Session déjà ouverte au lancement.
    if (LocalStorage.getAuthToken() != null) {
      await registerDevice();
    }
  }

  /// À appeler après une connexion : rattache cet appareil au compte.
  static Future<void> registerDevice() async {
    if (!_ready) return;
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      // getToken (déprécié) renvoie le jeton FCM classique, celui qu'attend
      // firebase-admin côté serveur ; le nouveau register() donne un identifiant
      // d'installation (FID), un autre type de cible.
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _send(token);
    } catch (e) {
      debugPrint('Enregistrement push impossible : $e');
    }
  }

  /// À appeler AVANT la déconnexion (la requête a besoin du jeton d'accès) :
  /// l'appareil ne recevra plus les notifications de ce compte.
  static Future<void> unregisterDevice() async {
    final token = _registeredToken;
    if (!_ready || token == null) return;
    try {
      await APIService.delete<dynamic>(
          path: '/devices', mapData: {'token': token});
    } catch (_) {
      // Au mieux : un jeton resté en base est nettoyé au prochain envoi raté.
    }
    _registeredToken = null;
  }

  static Future<void> _send(String token) async {
    try {
      await APIService.post(
        path: '/devices',
        mapData: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
        headers: _jsonHeaders,
      );
      _registeredToken = token;
    } catch (e) {
      debugPrint('Enregistrement du jeton push refusé : $e');
    }
  }
}
