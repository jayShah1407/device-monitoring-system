class DeviceStatus {
  final double? temperature;
  final String status;
  final bool online;
  final bool alert;
  final double threshold;
  final String? lastSeen;

  DeviceStatus({
    required this.temperature,
    required this.status,
    required this.online,
    required this.alert,
    required this.threshold,
    required this.lastSeen,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> json) => DeviceStatus(
        temperature: (json['temperature'] as num?)?.toDouble(),
        status: (json['status'] ?? 'OFF').toString(),
        online: json['online'] == true,
        alert: json['alert'] == true,
        threshold: (json['threshold'] as num?)?.toDouble() ?? 32.0,
        lastSeen: json['lastSeen'] as String?,
      );
}
