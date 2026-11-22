import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onCompleted;
  final Duration duration;

  const SplashScreen({
    super.key,
    this.onCompleted,
    this.duration = const Duration(milliseconds: 2750),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _ambientController;
  bool _completedNotified = false;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_completedNotified) {
        _completedNotified = true;
        widget.onCompleted?.call();
      }
    });

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF6FAF6),
              AppTheme.backgroundLight,
              Color(0xFFE2EFE2),
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_mainController, _ambientController]),
            builder: (context, _) {
              final progress = _mainController.value;

              return Column(
                children: [
                    const Spacer(flex: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.tagGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.primaryDark.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/app_logo_mark.png',
                            width: 16,
                            height: 16,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'RAHAYU AGRO FARM',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Smart Breeding\nDomba',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Sistem Silsilah, Rekomendasi Pasangan & Pemuliaan Terencana',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const Spacer(flex: 1),

                    // Scene Domba Lompat-Lompat Melewati Rintangan
                    SizedBox(
                      height: 230,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _JumpingSheepScenePainter(
                          progress: progress,
                          ambient: _ambientController.value,
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Progress bar bawah
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor:
                                  AppTheme.primaryDark.withValues(alpha: 0.14),
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            progress < 0.45
                                ? 'Menyiapkan data silsilah...'
                                : (progress < 0.85
                                    ? 'Menghubungkan layanan peternakan...'
                                    : 'Siap masuk ke aplikasi...'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _JumpingSheepScenePainter extends CustomPainter {
  final double progress;
  final double ambient;

  _JumpingSheepScenePainter({
    required this.progress,
    required this.ambient,
  });

  // Tiga waktu puncak lompatan saat rintangan melintas di bawah domba
  static const List<double> _jumpPeaks = [0.23, 0.53, 0.83];
  static const double _jumpHalfSpan = 0.125;

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height * 0.78;
    final sheepBaseX = size.width * 0.34;

    // 1. Matahari lembut & awan bergerak perlahan
    _drawSkyDecor(canvas, size, groundY);

    // 2. Bukit padang rumput latar belakang (parallax)
    _drawHills(canvas, size, groundY);

    // 3. Garis tanah & rumput
    _drawGround(canvas, size, groundY);

    // 4. Hitung status lompatan domba (0 = di tanah, 1 = puncak lompatan)
    double jumpArc = 0.0;
    double jumpPhase = -1.0; // 0..1 selama melompat
    for (final peak in _jumpPeaks) {
      final start = peak - _jumpHalfSpan;
      final end = peak + _jumpHalfSpan;
      if (progress >= start && progress <= end) {
        final u = (progress - start) / (_jumpHalfSpan * 2);
        jumpPhase = u;
        jumpArc = math.sin(math.pi * u);
        break;
      }
    }

    // Pantulan kecil saat mendarat atau berlari di tanah
    final trotBounce = jumpPhase < 0
        ? (math.sin(progress * math.pi * 24).abs() * 4.5)
        : 0.0;

    final maxJumpHeight = 76.0;
    final sheepOffsetY = -(jumpArc * maxJumpHeight) - trotBounce;

    // 5. Rintangan pagar kayu / balok jerami yang bergerak dari kanan ke kiri
    final scrollSpeed = size.width * 1.15;
    for (int i = 0; i < _jumpPeaks.length; i++) {
      final peak = _jumpPeaks[i];
      final obstacleX = sheepBaseX + (peak - progress) * scrollSpeed;
      if (obstacleX > -60 && obstacleX < size.width + 60) {
        if (i == 1) {
          _drawHayBaleObstacle(canvas, obstacleX, groundY);
        } else {
          _drawWoodenHurdle(canvas, obstacleX, groundY);
        }
      }
    }

    // 6. Bayangan domba di atas rumput (mengecil saat domba melompat tinggi)
    final shadowScale = 1.0 - (jumpArc * 0.45);
    final shadowPaint = Paint()
      ..color = AppTheme.primaryDark.withValues(alpha: 0.18 * shadowScale);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(sheepBaseX, groundY + 4),
        width: 58 * shadowScale,
        height: 11 * shadowScale,
      ),
      shadowPaint,
    );

    // 7. Efek debu kecil saat tolakan dan mendarat
    if (jumpPhase >= 0.02 && jumpPhase <= 0.22) {
      _drawDustPuffs(
        canvas,
        sheepBaseX - 22,
        groundY - 2,
        (jumpPhase - 0.02) / 0.20,
      );
    } else if (jumpPhase >= 0.80 && jumpPhase <= 0.99) {
      _drawDustPuffs(
        canvas,
        sheepBaseX + 12,
        groundY - 2,
        (jumpPhase - 0.80) / 0.19,
      );
    }

    // 8. Gambar Domba
    double tilt = 0.0;
    double scaleX = 1.0;
    double scaleY = 1.0;

    if (jumpPhase >= 0) {
      // Miring ke atas saat naik, datar di puncak, miring ke bawah saat turun
      tilt = (jumpPhase - 0.5) * 0.42;
      if (jumpPhase > 0.90) {
        // Squash lembut saat mendarat
        final land = math.sin(((jumpPhase - 0.90) / 0.10) * math.pi);
        scaleX = 1.0 + 0.08 * land;
        scaleY = 1.0 - 0.10 * land;
      }
    } else {
      tilt = math.sin(progress * math.pi * 24) * 0.03;
    }

    _drawSheep(
      canvas: canvas,
      center: Offset(sheepBaseX, groundY - 24 + sheepOffsetY),
      tilt: tilt,
      scaleX: scaleX,
      scaleY: scaleY,
      isJumping: jumpPhase >= 0,
      jumpPhase: jumpPhase,
      runPhase: progress * 12.0,
    );
  }

  void _drawSkyDecor(Canvas canvas, Size size, double groundY) {
    // Matahari hangat lembut
    final sunCenter = Offset(size.width * 0.82, size.height * 0.18);
    final sunGlow = Paint()
      ..color = const Color(0xFFF6D679).withValues(alpha: 0.28);
    canvas.drawCircle(sunCenter, 28 + math.sin(ambient * math.pi * 2) * 2, sunGlow);
    final sunCore = Paint()..color = const Color(0xFFF6D679).withValues(alpha: 0.72);
    canvas.drawCircle(sunCenter, 16, sunCore);

    // Awan bergerak pelan
    final cloudShift1 = (progress * 36) % (size.width + 120);
    _drawCloud(canvas, Offset(size.width * 0.22 - cloudShift1 * 0.4, 34), 1.0);
    _drawCloud(canvas, Offset(size.width * 0.68 - cloudShift1 * 0.25, 52), 0.78);
  }

  void _drawCloud(Canvas canvas, Offset pos, double scale) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);
    canvas.drawCircle(const Offset(0, 0), 12, paint);
    canvas.drawCircle(const Offset(13, -3), 15, paint);
    canvas.drawCircle(const Offset(27, 1), 11, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, 0, 48, 12),
        const Radius.circular(6),
      ),
      paint,
    );
    canvas.restore();
  }

  void _drawHills(Canvas canvas, Size size, double groundY) {
    final hillPaintBack = Paint()..color = const Color(0xFFD5E6D4);
    final hillPathBack = Path()
      ..moveTo(0, groundY)
      ..quadraticBezierTo(
        size.width * 0.25,
        groundY - 56,
        size.width * 0.55,
        groundY - 18,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        groundY - 50,
        size.width,
        groundY - 12,
      )
      ..lineTo(size.width, groundY)
      ..close();
    canvas.drawPath(hillPathBack, hillPaintBack);

    final hillPaintFront = Paint()..color = const Color(0xFFC2DBC1);
    final hillPathFront = Path()
      ..moveTo(0, groundY)
      ..quadraticBezierTo(
        size.width * 0.18,
        groundY - 22,
        size.width * 0.45,
        groundY - 36,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        groundY - 10,
        size.width,
        groundY - 32,
      )
      ..lineTo(size.width, groundY)
      ..close();
    canvas.drawPath(hillPathFront, hillPaintFront);
  }

  void _drawGround(Canvas canvas, Size size, double groundY) {
    final turfRect = Rect.fromLTWH(0, groundY, size.width, size.height - groundY);
    final turfPaint = Paint()..color = const Color(0xFF4F7A48);
    canvas.drawRect(turfRect, turfPaint);

    // Strip rumput atas lebih terang
    final topStrip = Paint()..color = const Color(0xFF6B9862);
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, 7), topStrip);

    // Garis-garis rumput bergerak untuk efek lari
    final bladePaint = Paint()
      ..color = const Color(0xFF395135)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final spacing = 34.0;
    final offset = (progress * size.width * 1.15) % spacing;
    for (double x = -offset; x < size.width + spacing; x += spacing) {
      canvas.drawLine(
        Offset(x, groundY + 12),
        Offset(x - 6, groundY + 17),
        bladePaint,
      );
      canvas.drawLine(
        Offset(x + 14, groundY + 24),
        Offset(x + 9, groundY + 28),
        bladePaint,
      );
    }
  }

  void _drawWoodenHurdle(Canvas canvas, double x, double groundY) {
    final woodDark = Paint()..color = const Color(0xFF7B5333);
    final woodLight = Paint()..color = const Color(0xFFA57449);
    final stripePaint = Paint()..color = const Color(0xFFFDF8EE);

    // Bayangan pagar
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY + 3), width: 34, height: 8),
      Paint()..color = AppTheme.primaryDark.withValues(alpha: 0.16),
    );

    // Tiang vertikal kiri & kanan
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 12, groundY - 40, 7, 42),
        const Radius.circular(2),
      ),
      woodDark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 5, groundY - 40, 7, 42),
        const Radius.circular(2),
      ),
      woodDark,
    );

    // Palang horizontal atas & bawah
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 16, groundY - 35, 32, 8),
        const Radius.circular(3),
      ),
      woodLight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 15, groundY - 19, 30, 7),
        const Radius.circular(3),
      ),
      woodLight,
    );

    // Aksen putih kecil pada palang atas agar kontras seperti rintangan
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 6, groundY - 34, 12, 6),
        const Radius.circular(2),
      ),
      stripePaint,
    );
  }

  void _drawHayBaleObstacle(Canvas canvas, double x, double groundY) {
    final hayBase = Paint()..color = const Color(0xFFD9A84E);
    final hayHighlight = Paint()..color = const Color(0xFFEAC572);
    final ropePaint = Paint()
      ..color = const Color(0xFF7B5333)
      ..strokeWidth = 2.2;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY + 3), width: 42, height: 8),
      Paint()..color = AppTheme.primaryDark.withValues(alpha: 0.16),
    );

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x - 18, groundY - 32, 36, 33),
      const Radius.circular(7),
    );
    canvas.drawRRect(rect, hayBase);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 16, groundY - 30, 32, 10),
        const Radius.circular(5),
      ),
      hayHighlight,
    );

    // Tali pengikat bal jerami
    canvas.drawLine(
      Offset(x - 8, groundY - 32),
      Offset(x - 8, groundY + 1),
      ropePaint,
    );
    canvas.drawLine(
      Offset(x + 8, groundY - 32),
      Offset(x + 8, groundY + 1),
      ropePaint,
    );
  }

  void _drawDustPuffs(Canvas canvas, double x, double y, double t) {
    final alpha = (1.0 - t).clamp(0.0, 1.0) * 0.55;
    final paint = Paint()..color = Colors.white.withValues(alpha: alpha);
    canvas.drawCircle(Offset(x - t * 14, y - t * 6), 4 + t * 5, paint);
    canvas.drawCircle(Offset(x - 8 - t * 18, y - t * 11), 3 + t * 4, paint);
  }

  void _drawSheep({
    required Canvas canvas,
    required Offset center,
    required double tilt,
    required double scaleX,
    required double scaleY,
    required bool isJumping,
    required double jumpPhase,
    required double runPhase,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    canvas.scale(scaleX, scaleY);

    final darkLimb = Paint()
      ..color = const Color(0xFF2C3E2B)
      ..strokeWidth = 4.8
      ..strokeCap = StrokeCap.round;

    // 1. Kaki (4 kaki animasi lari / menekuk saat melompat)
    final legSwing = isJumping
        ? 0.55 * math.sin(math.pi * jumpPhase)
        : math.sin(runPhase * math.pi * 2) * 0.45;

    // Kaki belakang
    _drawLeg(canvas, const Offset(-14, 10), -0.35 - legSwing, darkLimb);
    _drawLeg(canvas, const Offset(-8, 11), 0.25 + legSwing * 0.7, darkLimb);
    // Kaki depan
    _drawLeg(canvas, const Offset(10, 11), 0.35 + legSwing, darkLimb);
    _drawLeg(canvas, const Offset(15, 10), -0.25 - legSwing * 0.7, darkLimb);

    // 2. Ekor kecil berbulu di kiri
    final woolShadow = Paint()..color = const Color(0xFFE7E4D8);
    final woolMain = Paint()..color = const Color(0xFFFFFDF7);
    canvas.drawCircle(const Offset(-25, 2), 6.5, woolShadow);
    canvas.drawCircle(const Offset(-24, 1), 5.5, woolMain);

    // 3. Tubuh bulu domba (kumpulan lingkaran empuk)
    final bodyPuffs = <Offset, double>{
      const Offset(-14, 2): 13,
      const Offset(-4, -5): 15,
      const Offset(8, -4): 14,
      const Offset(16, 3): 11,
      const Offset(4, 6): 13,
      const Offset(-8, 6): 12,
    };

    for (final entry in bodyPuffs.entries) {
      canvas.drawCircle(
        Offset(entry.key.dx, entry.key.dy + 2),
        entry.value,
        woolShadow,
      );
    }
    for (final entry in bodyPuffs.entries) {
      canvas.drawCircle(entry.key, entry.value, woolMain);
    }

    // 4. Kepala & telinga menghadap ke kanan
    final headCenter = const Offset(23, -4);
    final facePaint = Paint()..color = const Color(0xFF2C3E2B);

    // Telinga belakang & depan
    canvas.save();
    canvas.translate(headCenter.dx - 5, headCenter.dy - 6);
    canvas.rotate(-0.45);
    canvas.drawOval(
      const Rect.fromLTWH(-8, -3, 12, 6),
      facePaint,
    );
    canvas.restore();

    // Wajah oval
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: 19, height: 15),
      facePaint,
    );

    // Telinga depan + eartag hijau khas peternakan
    canvas.save();
    canvas.translate(headCenter.dx - 2, headCenter.dy - 3);
    canvas.rotate(0.35);
    canvas.drawOval(
      const Rect.fromLTWH(-9, -2, 11, 5.5),
      facePaint,
    );
    canvas.drawCircle(
      const Offset(-5, 2),
      2.3,
      Paint()..color = const Color(0xFFF6D679),
    );
    canvas.restore();

    // Jambul bulu di atas kepala
    canvas.drawCircle(Offset(headCenter.dx - 2, headCenter.dy - 8), 6, woolMain);
    canvas.drawCircle(Offset(headCenter.dx + 3, headCenter.dy - 7), 4.8, woolMain);

    // Mata lucu
    canvas.drawCircle(
      Offset(headCenter.dx + 4, headCenter.dy - 2),
      2.2,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(headCenter.dx + 4.7, headCenter.dy - 2),
      1.1,
      Paint()..color = const Color(0xFF1B2C1A),
    );

    canvas.restore();
  }

  void _drawLeg(Canvas canvas, Offset hip, double angle, Paint paint) {
    final end = Offset(
      hip.dx + math.sin(angle) * 14,
      hip.dy + math.cos(angle) * 14,
    );
    canvas.drawLine(hip, end, paint);
  }

  @override
  bool shouldRepaint(covariant _JumpingSheepScenePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.ambient != ambient;
  }
}
