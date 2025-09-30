class AppSettings {
  final int workMinutes;
  final int restSeconds;
  final bool enableNotifications;
  final bool enableSound;

  const AppSettings({
    this.workMinutes = 20,
    this.restSeconds = 20,
    this.enableNotifications = true,
    this.enableSound = true,
  });

  AppSettings copyWith({
    int? workMinutes,
    int? restSeconds,
    bool? enableNotifications,
    bool? enableSound,
  }) {
    return AppSettings(
      workMinutes: workMinutes ?? this.workMinutes,
      restSeconds: restSeconds ?? this.restSeconds,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableSound: enableSound ?? this.enableSound,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workMinutes': workMinutes,
      'restSeconds': restSeconds,
      'enableNotifications': enableNotifications,
      'enableSound': enableSound,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      workMinutes: json['workMinutes'] ?? 20,
      restSeconds: json['restSeconds'] ?? 20,
      enableNotifications: json['enableNotifications'] ?? true,
      enableSound: json['enableSound'] ?? true,
    );
  }
}