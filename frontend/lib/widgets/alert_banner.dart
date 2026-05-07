import 'package:flutter/material.dart';

class AlertBanner extends StatelessWidget {
  final double threshold;
  const AlertBanner({super.key, required this.threshold});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Temperature above ${threshold.toStringAsFixed(0)}°C threshold',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
