import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:mone_nguema/models.dart';

/// Service de notifications push locales (Jalon 6).
///
/// Encapsule [FlutterLocalNotificationsPlugin]. Le service est
/// auto-initialisant : `main.dart` n'a pas besoin d'être modifié, chaque
/// méthode d'envoi appelle [init] avant d'afficher la notification.
///
/// En dehors d'un appareil Android (tests, desktop), l'initialisation et
/// l'affichage échouent silencieusement via try/catch afin de ne pas faire
/// planter l'application.
class PushService {
  /// Plugin natif sous-jacent.
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Indique si l'initialisation a déjà réussi (évite les appels répétés).
  bool _pret = false;

  /// Identifiant du canal Android dédié aux alertes MONE.
  static const String _idCanal = 'mone_alertes';

  /// Nom lisible du canal Android.
  static const String _nomCanal = 'Alertes MONE';

  /// Initialise le plugin et crée le canal Android.
  ///
  /// Idempotent : ne fait rien si déjà initialisé. Toute erreur est capturée
  /// et journalisée pour rester sans effet hors appareil / en test.
  Future<void> init() async {
    if (_pret) return;
    try {
      const reglages = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(reglages);

      // Canal Android (obligatoire à partir d'Android 8.0).
      const canal = AndroidNotificationChannel(
        _idCanal,
        _nomCanal,
        description: 'Stock critique, fiches de paie',
        importance: Importance.high,
      );
      final implAndroid = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await implAndroid?.createNotificationChannel(canal);

      // Demande de permission requise sur Android 13+ (API 33).
      await implAndroid?.requestNotificationsPermission();

      _pret = true;
    } catch (e) {
      debugPrint('PushService.init() ignoré : $e');
    }
  }

  /// Notifie qu'une matière première est passée sous son seuil critique.
  Future<void> notifyStockAlert(RawMaterial m) async {
    await init();
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _idCanal,
          _nomCanal,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        // Identifiant stable et positif, propre à la matière.
        m.nom.hashCode & 0x7fffffff,
        'Stock critique — ${m.nom}',
        'Ratio réserve ${m.ratio.toStringAsFixed(1)}% sous le seuil',
        details,
      );
    } catch (e) {
      debugPrint('PushService.notifyStockAlert() ignoré : $e');
    }
  }

  /// Notifie qu'une fiche de paie est disponible pour un employé.
  Future<void> notifyPayslipReady(Employee e) async {
    await init();
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _idCanal,
          _nomCanal,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        e.nom.hashCode & 0x7fffffff,
        'Fiche de paie disponible',
        '${e.nom} · Mai 2026',
        details,
      );
    } catch (erreur) {
      debugPrint('PushService.notifyPayslipReady() ignoré : $erreur');
    }
  }
}

/// Instance unique partagée dans toute l'application.
final pushService = PushService();
