class LogEntry {
  final double? temperature;
  final String status;
  final String timestamp;
  final bool alert;

  LogEntry({
    required this.temperature,
    required this.status,
    required this.timestamp,
    required this.alert,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
        temperature: (json['temperature'] as num?)?.toDouble(),
        status: (json['status'] ?? '').toString(),
        timestamp: (json['timestamp'] ?? '').toString(),
        alert: json['alert'] == true,
      );
}
