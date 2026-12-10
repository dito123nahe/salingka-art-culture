import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import '../widgets/minang_pattern.dart';
import 'lock_screen.dart';

class SplashScreen extends StatefulWidget {
  final Duration duration;
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 4500),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progress;
  late final AnimationController _orbit;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _orbit = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _progress = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _goHome();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    _orbit.dispose();
    super.dispose();
  }

  void _goHome() {
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, _, _) => const LockScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  String _statusText(double t) {
    if (t < 0.35) return 'Menyiapkan panggung sanggar...';
    if (t < 0.72) return 'Menyelaraskan jadwal & repertoar...';
    return 'Selamat datang, Uda & Uni!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _goHome,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF530E0E), AppTheme.marun, Color(0xFF420909)],
            ),
          ),
          child: Stack(
            children: [
              // Latar motif songket berdenyut halus
              Positioned.fill(
                child:
                    CustomPaint(
                          painter: SongketPatternPainter(
                            color: AppTheme.emasTerang,
                            spacing: 34,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 900.ms)
                        .then()
                        .fade(begin: 1.0, end: 0.75, duration: 2000.ms),
              ),

              // Cahaya radial emas di tengah
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.1),
                        radius: 0.75,
                        colors: [
                          AppTheme.emas.withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Partikel kilau emas melayang
              ..._sparkleParticles(),

              // Bingkai sudut emas khas Minang
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: CustomPaint(
                      painter: _CornerFramePainter(
                        color: AppTheme.emasTerang.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 250.ms, duration: 800.ms),
              ),

              // Konten utama tengah
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge atas
                      Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.emasTerang.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: const Text(
                              '✦  IMAMI SURABAYA  ✦',
                              style: TextStyle(
                                color: AppTheme.emasTerang,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 550.ms)
                          .slideY(begin: -0.35, end: 0, curve: Curves.easeOut),

                      const SizedBox(height: 26),

                      // Emblem logo dengan 2 cincin berputar berlawanan arah
                      SizedBox(
                        width: 204,
                        height: 204,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Aura emas berdenyut
                            Container(
                                  width: 192,
                                  height: 192,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.emas.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 42,
                                        spreadRadius: 8,
                                      ),
                                    ],
                                  ),
                                )
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .scale(
                                  begin: const Offset(0.92, 0.92),
                                  end: const Offset(1.06, 1.06),
                                  duration: 1500.ms,
                                  curve: Curves.easeInOut,
                                )
                                .fadeIn(duration: 600.ms),

                            // Cincin ornamen luar berputar searah jarum jam
                            RotationTransition(
                                  turns: _orbit,
                                  child: CustomPaint(
                                    size: const Size(196, 196),
                                    painter: _OrnateRingPainter(
                                      color: AppTheme.emasTerang.withValues(
                                        alpha: 0.65,
                                      ),
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 200.ms, duration: 700.ms)
                                .scale(
                                  begin: const Offset(0.75, 0.75),
                                  end: const Offset(1.0, 1.0),
                                  duration: 800.ms,
                                  curve: Curves.easeOutBack,
                                ),

                            // Cincin dalam berputar berlawanan arah
                            RotationTransition(
                              turns: Tween<double>(
                                begin: 1.0,
                                end: 0.0,
                              ).animate(_orbit),
                              child: CustomPaint(
                                size: const Size(168, 168),
                                painter: _DashedInnerRingPainter(
                                  color: Colors.white.withValues(alpha: 0.4),
                                ),
                              ),
                            ).animate().fadeIn(delay: 350.ms, duration: 600.ms),

                            // Logo utama Salingka
                            Container(
                                  width: 140,
                                  height: 140,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppTheme.emasTerang,
                                      width: 2.8,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 26,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/splash_logo.png',
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Image.asset(
                                        'assets/logo1.png',
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.theater_comedy,
                                          color: AppTheme.marun,
                                          size: 64,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 600.ms)
                                .scale(
                                  begin: const Offset(0.45, 0.45),
                                  end: const Offset(1.0, 1.0),
                                  duration: 850.ms,
                                  curve: Curves.easeOutBack,
                                )
                                .rotate(
                                  begin: -0.06,
                                  end: 0,
                                  duration: 850.ms,
                                  curve: Curves.easeOutCubic,
                                )
                                .then(delay: 250.ms)
                                .shimmer(
                                  duration: 1100.ms,
                                  color: AppTheme.emasTerang.withValues(
                                    alpha: 0.42,
                                  ),
                                )
                                .then(delay: 400.ms)
                                .shimmer(
                                  duration: 1100.ms,
                                  color: AppTheme.emasTerang.withValues(
                                    alpha: 0.32,
                                  ),
                                ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Judul utama
                      Text(
                            'Salingka Art & Culture',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                  fontWeight: FontWeight.w800,
                                ),
                          )
                          .animate()
                          .fadeIn(delay: 650.ms, duration: 600.ms)
                          .slideY(
                            begin: 0.3,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutCubic,
                          ),

                      const SizedBox(height: 12),

                      // Divider berlian emas
                      Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 44,
                                height: 2,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      AppTheme.emasTerang,
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                transform: Matrix4.rotationZ(math.pi / 4),
                                transformAlignment: Alignment.center,
                                color: AppTheme.emasTerang,
                              ),
                              Container(
                                width: 44,
                                height: 2,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.emasTerang,
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                          .animate()
                          .fadeIn(delay: 950.ms, duration: 500.ms)
                          .scaleX(
                            begin: 0.1,
                            end: 1.0,
                            duration: 550.ms,
                            curve: Curves.easeOutCubic,
                          ),

                      const SizedBox(height: 12),

                      const Text(
                            'Sanggar Seni & Budaya Minang • IMAMI Surabaya',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 1150.ms, duration: 550.ms)
                          .slideY(begin: 0.25, end: 0),

                      const SizedBox(height: 14),

                      Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: const Text(
                              '“Barek Samo Dipikua, Ringan Samo Dijinjiang”',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppTheme.emasTerang,
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 1600.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),
                    ],
                  ),
                ),
              ),

              // Progress bar & status dinamis di bawah
              Positioned(
                left: 36,
                right: 36,
                bottom: 34,
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (_, _) {
                    final val = _progress.value;
                    final pct = (val * 100).round();
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _statusText(val),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '$pct%',
                              style: const TextStyle(
                                color: AppTheme.emasTerang,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: val,
                            minHeight: 5,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.16,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.emasTerang,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Ketuk di mana saja untuk masuk ›',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ).animate().fadeIn(delay: 1400.ms, duration: 500.ms),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sparkleParticles() {
    const specs = [
      (0.14, 0.22, 5.0, 0),
      (0.84, 0.18, 6.0, 350),
      (0.22, 0.72, 4.5, 650),
      (0.78, 0.66, 5.5, 250),
      (0.10, 0.48, 4.0, 900),
      (0.88, 0.44, 4.5, 500),
    ];

    return [
      for (final s in specs)
        Positioned.fill(
          child: Align(
            alignment: FractionalOffset(s.$1, s.$2),
            child:
                Container(
                      width: s.$3,
                      height: s.$3,
                      decoration: BoxDecoration(
                        color: AppTheme.emasTerang,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.emasTerang.withValues(alpha: 0.7),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    )
                    .animate(
                      delay: s.$4.ms,
                      onPlay: (c) => c.repeat(reverse: true),
                    )
                    .fade(begin: 0.15, end: 0.85, duration: 1400.ms)
                    .moveY(begin: 8, end: -10, duration: 1800.ms)
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1.25, 1.25),
                      duration: 1400.ms,
                    ),
          ),
        ),
    ];
  }
}

class _OrnateRingPainter extends CustomPainter {
  final Color color;
  const _OrnateRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2 - 4;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    // 4 busur emas simetris
    for (var i = 0; i < 4; i++) {
      final start = i * (math.pi / 2) + 0.18;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start,
        math.pi / 2 - 0.36,
        false,
        arcPaint,
      );
    }

    // 4 titik permata di antara busur
    final dotPaint = Paint()..color = color;
    for (var i = 0; i < 4; i++) {
      final angle = i * (math.pi / 2);
      final dx = center.dx + r * math.cos(angle);
      final dy = center.dy + r * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrnateRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DashedInnerRingPainter extends CustomPainter {
  final Color color;
  const _DashedInnerRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2 - 2;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    const count = 24;
    const step = (2 * math.pi) / count;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * step,
        step * 0.45,
        false,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedInnerRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CornerFramePainter extends CustomPainter {
  final Color color;
  const _CornerFramePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const len = 26.0;
    // Kiri atas
    canvas.drawLine(Offset.zero, const Offset(len, 0), p);
    canvas.drawLine(Offset.zero, const Offset(0, len), p);
    // Kanan atas
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), p);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), p);
    // Kiri bawah
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), p);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), p);
    // Kanan bawah
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      p,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerFramePainter oldDelegate) =>
      oldDelegate.color != color;
}
