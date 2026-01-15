class NotificationSound {
  final String id;
  final String name;
  final String? soundFile;

  const NotificationSound({
    required this.id,
    required this.name,
    this.soundFile,
  });

  static const List<NotificationSound> availableSounds = [
    NotificationSound(
      id: 'default',
      name: '🔔 Son par défaut',
      soundFile: null,
    ),
    NotificationSound(id: 'alarm', name: '⏰ Alarme forte', soundFile: 'alarm'),
    NotificationSound(
      id: 'notification',
      name: '📢 Notification standard',
      soundFile: 'notification',
    ),
    NotificationSound(
      id: 'custom',
      name: '🎵 Musique personnalisée',
      soundFile: 'custom',
    ),
  ];

  static NotificationSound getById(String id) {
    return availableSounds.firstWhere(
      (sound) => sound.id == id,
      orElse: () => availableSounds.first,
    );
  }
}
