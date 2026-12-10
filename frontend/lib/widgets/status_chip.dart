import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  static Color warna(String s) {
    switch (s) {
      case 'lunas':
        return const Color(0xFF2E7D32);
      case 'selesai':
        return const Color(0xFF546E7A);
      case 'batal':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFE08A00);
    }
  }

  static String label(String s) {
    switch (s) {
      case 'lunas':
        return 'LUNAS';
      case 'selesai':
        return 'SELESAI';
      case 'batal':
        return 'BATAL';
      default:
        return 'DP';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = warna(status);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? Color.lerp(c, Colors.white, 0.35)! : c;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: dark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label(status),
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
