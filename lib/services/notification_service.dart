import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/rappel.dart';
import 'audio_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        // Jouer la musique personnalisée quand l'utilisateur clique sur la notification
        if (details.payload != null && details.payload!.isNotEmpty) {
          try {
            await AudioService().playCustomSound(details.payload!);
          } catch (e) {
            print('Erreur lecture audio: $e');
          }
        }
      },
    );

    // Callback pour les notifications en arrière-plan (Android)
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.initialize(
          const AndroidInitializationSettings('@mipmap/ic_launcher'),
          onDidReceiveNotificationResponse: (details) async {
            // Jouer automatiquement quand la notification apparaît
            if (details.payload != null && details.payload!.isNotEmpty) {
              try {
                await AudioService().playCustomSound(details.payload!);
              } catch (e) {
                print('Erreur lecture audio background: $e');
              }
            }
          },
        );

    // Créer un canal de notification avec son
    const androidChannel = AndroidNotificationChannel(
      'rappels_sante_v2',
      'Rappels Santé',
      description: 'Notifications pour les rappels de santé',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);

    // Demander toutes les permissions nécessaires
    final androidImplementation = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      // Permission pour les notifications
      await androidImplementation.requestNotificationsPermission();

      // Permission pour les alarmes exactes (Android 12+)
      await androidImplementation.requestExactAlarmsPermission();
    }

    _initialized = true;
  }

  Future<void> scheduleRappel(Rappel rappel) async {
    if (!_initialized) await initialize();

    // Annuler les anciennes notifications pour ce rappel
    if (rappel.id != null) {
      await cancelRappel(rappel.id!);
    }

    if (!rappel.actif) return;

    // Créer une notification pour chaque jour de la semaine
    for (final jour in rappel.joursSemaine) {
      final notificationId = _getNotificationId(rappel.id!, jour);

      final scheduledDate = _getNextScheduledDate(
        jour,
        rappel.heureRappel.hour,
        rappel.heureRappel.minute,
      );

      await _notifications.zonedSchedule(
        notificationId,
        _getTitle(rappel.type),
        rappel.titre,
        scheduledDate,
        _getNotificationDetails(
          rappel.titre,
          _getTitle(rappel.type),
          rappel.soundId,
          customSoundPath: rappel.customSoundPath,
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: rappel.soundId == 'custom' ? rappel.customSoundPath : null,
      );
    }
  }

  Future<void> cancelRappel(String rappelId) async {
    // Annuler les notifications pour tous les jours de la semaine
    for (int jour = 1; jour <= 7; jour++) {
      final notificationId = _getNotificationId(rappelId, jour);
      await _notifications.cancel(notificationId);
    }
  }

  Future<void> cancelAllRappels() async {
    await _notifications.cancelAll();
  }

  int _getNotificationId(String rappelId, int jour) {
    // Créer un ID unique basé sur le rappel et le jour
    return (rappelId.hashCode % 100000) * 10 + jour;
  }

  tz.TZDateTime _getNextScheduledDate(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);

    // Créer la date pour aujourd'hui à l'heure spécifiée
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Si c'est aujourd'hui et que le jour de la semaine correspond
    if (scheduledDate.weekday == weekday && scheduledDate.isAfter(now)) {
      return scheduledDate;
    }

    // Sinon, chercher le prochain jour qui correspond
    int daysToAdd = (weekday - scheduledDate.weekday + 7) % 7;
    if (daysToAdd == 0) {
      daysToAdd = 7; // La semaine prochaine
    }

    scheduledDate = scheduledDate.add(Duration(days: daysToAdd));

    return scheduledDate;
  }

  String _getTitle(String type) {
    switch (type) {
      case 'medicament':
        return '💊 Rappel Médicament';
      case 'hydratation':
        return '💧 Rappel Hydratation';
      case 'sommeil':
        return '😴 Rappel Sommeil';
      default:
        return '🔔 Rappel';
    }
  }

  NotificationDetails _getNotificationDetails(
    String message,
    String title,
    String soundId, {
    String? customSoundPath,
  }) {
    AndroidNotificationSound? sound;
    String? payload;

    if (soundId == 'custom' && customSoundPath != null) {
      // Pour la musique personnalisée, on utilise le son par défaut
      // et on joue la musique via just_audio au clic sur la notification
      sound = null; // Son de notification standard
      payload = customSoundPath; // Chemin stocké dans payload
    } else if (soundId == 'alarm') {
      // Son d'alarme système fort
      sound = const UriAndroidNotificationSound(
        'content://settings/system/alarm_alert',
      );
    } else if (soundId == 'notification') {
      // Son de notification système
      sound = const UriAndroidNotificationSound(
        'content://settings/system/notification_sound',
      );
    }
    // Si soundId == 'default', on laisse sound à null pour utiliser le son par défaut

    return NotificationDetails(
      android: AndroidNotificationDetails(
        'rappels_sante_v2',
        'Rappels Santé',
        channelDescription: 'Notifications pour les rappels de santé',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: sound,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
        enableLights: true,
        visibility: NotificationVisibility.public,
        showWhen: true,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.reminder,
        styleInformation: BigTextStyleInformation(
          message,
          contentTitle: title,
          summaryText: 'Rappel Santé',
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  // Méthode de test pour envoyer une notification immédiate
  Future<void> showTestNotification(String titre, String message) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      999999, // ID unique pour les tests
      titre,
      message,
      _getNotificationDetails(message, titre, 'default'),
    );
  }
}
