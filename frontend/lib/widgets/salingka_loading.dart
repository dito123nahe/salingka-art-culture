import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';

class SalingkaLoading extends StatefulWidget {
  final String pesan;
  final bool compact;

  const SalingkaLoading({
    super.key,
    this.pesan = 'Memuat data sanggar...',
    this.compact = false,
  });

  @override
  State<SalingkaLoading> createState() => _SalingkaLoadingState();
}

class _SalingkaLoadingState extends State<SalingkaLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Widget _emblem(double size) {
    final dark = AppTheme.isDark(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _spin,
            child: CustomPaint(
              size: Size(size, size),
              painter: _RingPainter(
                primary: dark ? AppTheme.emasTerang : AppTheme.marun,
                accent: AppTheme.emas,
              ),
            ),
          ),
          Container(
                width: size * 0.68,
                height: size * 0.68,
                padding: EdgeInsets.all(size * 0.08),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.marun.withValues(alpha: 0.16),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/logo1.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.theater_comedy,
                      color: AppTheme.marun,
                      size: size * 0.36,
                    ),
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(0.94, 0.94),
                end: const Offset(1.04, 1.04),
                duration: 900.ms,
                curve: Curves.easeInOut,
              ),
        ],
      ),
    );
  }

  Widget _dots() {
    final dark = AppTheme.isDark(context);
    final dotColor = dark ? AppTheme.emasTerang : AppTheme.marun;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == 1 ? AppTheme.emas : dotColor,
                  shape: BoxShape.circle,
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                delay: (i * 180).ms,
                begin: const Offset(0.6, 0.6),
                end: const Offset(1.15, 1.15),
                duration: 550.ms,
              )
              .fade(delay: (i * 180).ms, begin: 0.4, end: 1.0, duration: 550.ms),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.softSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder(context)),
        ),
        child: Row(
          children: [
            _emblem(38),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.pesan,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _dots(),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _emblem(82),
            const SizedBox(height: 16),
            _dots(),
            const SizedBox(height: 10),
            Text(
              widget.pesan,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color primary;
  final Color accent;

  _RingPainter({required this.primary, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 3;

    final track = Paint()
      ..color = accent.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..shader = SweepGradient(
        colors: [primary.withValues(alpha: 0.05), accent, primary],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      math.pi * 1.45,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.accent != accent;
}
