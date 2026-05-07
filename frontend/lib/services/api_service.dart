import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/device_status.dart';
import '../models/log_entry.dart';

class ToggleResult {
  final bool ok;
  final String? message;
  ToggleResult(this.ok, this.message);
}

class ApiService {
  Future<DeviceStatus> getStatus() async {
    final res = await http.get(Uri.parse('$baseUrl/api/status'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load status (${res.statusCode})');
    }
    return DeviceStatus.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<LogEntry>> getLogs() async {
    final res = await http.get(Uri.parse('$baseUrl/api/logs'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load logs (${res.statusCode})');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return (json['logs'] as List)
        .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ToggleResult> toggle() async {
    try {
      final res = await http.post(Uri.parse('$baseUrl/api/toggle'));
      if (res.statusCode == 200) return ToggleResult(true, null);
      try {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        return ToggleResult(
          false,
          (body['message'] as String?) ?? 'Toggle failed (${res.statusCode})',
        );
      } catch (_) {
        return ToggleResult(false, 'Toggle failed (${res.statusCode})');
      }
    } catch (_) {
      return ToggleResult(false, 'Cannot reach backend at $baseUrl');
    }
  }
}
