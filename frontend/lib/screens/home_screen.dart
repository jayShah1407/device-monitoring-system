import 'dart:async';

import 'package:flutter/material.dart';

import '../models/device_status.dart';
import '../models/log_entry.dart';
import '../services/api_service.dart';
import '../widgets/alert_banner.dart';
import '../widgets/connection_pill.dart';
import '../widgets/error_banner.dart';
import '../widgets/live_card.dart';
import '../widgets/log_tile.dart';
import '../widgets/toggle_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  DeviceStatus? _status;
  List<LogEntry> _logs = [];
  Timer? _timer;
  bool _toggling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final results = await Future.wait([_api.getStatus(), _api.getLogs()]);
      if (!mounted) return;
      setState(() {
        _status = results[0] as DeviceStatus;
        _logs = results[1] as List<LogEntry>;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Cannot reach backend');
    }
  }

  Future<void> _toggle() async {
    setState(() => _toggling = true);
    final result = await _api.toggle();
    await Future.delayed(const Duration(milliseconds: 400));
    await _refresh();
    if (!mounted) return;
    setState(() => _toggling = false);

    if (!result.ok && result.message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: Colors.black,
            content: Text(
              result.message!,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Device Monitor',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: Colors.black,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(message: _error!),
            ConnectionPill(online: s?.online ?? false),
            const SizedBox(height: 16),
            LiveCard(status: s),
            const SizedBox(height: 12),
            if (s != null && s.alert) AlertBanner(threshold: s.threshold),
            const SizedBox(height: 16),
            ToggleButton(
              status: s?.status ?? 'OFF',
              loading: _toggling,
              onPressed: s == null ? null : _toggle,
            ),
            const SizedBox(height: 24),
            const Text(
              'History (last 20)',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            if (_logs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No data yet',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else
              ..._logs.map((log) => LogTile(log: log)),
          ],
        ),
      ),
    );
  }
}
