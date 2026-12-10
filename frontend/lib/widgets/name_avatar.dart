import 'package:flutter/material.dart';

class NameAvatar extends StatelessWidget {
  final String nama;
  final double radius;
  const NameAvatar(this.nama, {super.key, this.radius = 24});

  static const _warna = [
    Color(0xFF8B1E1E),
    Color(0xFFC9A227),
    Color(0xFF546E7A),
    Color(0xFF2E7D32),
    Color(0xFF6A4C93),
    Color(0xFFD1603D),
  ];

  String get _inisial {
    final p = nama.trim().split(RegExp(r'\s+'));
    if (p.isEmpty || p[0].isEmpty) return '?';
    return p.length == 1
        ? p[0][0].toUpperCase()
        : (p[0][0] + p[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = _warna[nama.codeUnits.fold(0, (a, b) => a + b) % _warna.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: c.withValues(alpha: 0.15),
      child: Text(
        _inisial,
        style: TextStyle(
          color: c,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}
