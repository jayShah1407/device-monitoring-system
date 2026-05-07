import 'package:flutter/material.dart';

class ConnectionPill extends StatelessWidget {
  final bool online;
  const ConnectionPill({super.key, required this.online});

  @override
  Widget build(BuildContext context) {
    final bg = online ? Colors.black : Colors.white;
    final fg = online ? Colors.white : Colors.black;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: Colors.black, width: 1.5),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              online ? 'ONLINE' : 'OFFLINE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
