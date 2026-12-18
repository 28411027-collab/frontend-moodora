import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color yellow = Color(0xFFF8D95A);
  static const Color ivory = Color(0xFFFFF9EA);
  static const Color brown = Color(0xFF765B3E);
  static const Color charcoal = Color(0xFF38352F);

  late AnimationController _introController;
  late AnimationController _pulseController;
  late AnimationController _particleController;
  late AnimationController _loadingController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..repeat();

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0, 0.45, curve: Curves.easeIn),
    );

    _textFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.35, 0.85, curve: Curves.easeIn),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _introController,
            curve: const Interval(0.35, 0.9, curve: Curves.easeOutCubic),
          ),
        );

    _introController.forward();

    _cekTokenTersimpan();
  }

  Future<void> _cekTokenTersimpan() async {
    // Beri waktu agar animasi intro terlihat.
    await Future.delayed(const Duration(milliseconds: 2600));

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      body: Stack(
        children: [
          // Soft yellow background decorations
          Positioned(
            top: -100,
            right: -90,
            child: _softCircle(240, yellow.withValues(alpha: 0.17)),
          ),
          Positioned(
            bottom: -110,
            left: -100,
            child: _softCircle(260, yellow.withValues(alpha: 0.14)),
          ),

          // Floating particles
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _ParticlePainter(
                  progress: _particleController.value,
                  color: yellow,
                ),
              );
            },
          ),

          // Main content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated logo
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulse = _pulseController.value;

                    return Transform.scale(
                      scale: 1 + (pulse * 0.045),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 170 + (pulse * 13),
                            height: 170 + (pulse * 13),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: yellow.withValues(alpha: 0.12),
                            ),
                          ),
                          Container(
                            width: 145,
                            height: 145,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: yellow.withValues(alpha: 0.20),
                            ),
                          ),
                          ScaleTransition(
                            scale: _logoScale,
                            child: FadeTransition(
                              opacity: _logoFade,
                              child: Container(
                                width: 112,
                                height: 112,
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: yellow,
                                  borderRadius: BorderRadius.circular(34),
                                  boxShadow: [
                                    BoxShadow(
                                      color: brown.withValues(alpha: 0.13),
                                      blurRadius: 25,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Image.asset(
                                    'assets/icon/moodora_icon.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, error, stackTrace) {
                                      return const Icon(
                                        Icons.spa_rounded,
                                        color: brown,
                                        size: 60,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 35),

                // Animated brand name
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        const Text(
                          'Moodora',
                          style: TextStyle(
                            fontSize: 37,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: charcoal,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'A little space to understand yourself.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: brown,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                // Animated loading dots
                FadeTransition(
                  opacity: _textFade,
                  child: AnimatedBuilder(
                    animation: _loadingController,
                    builder: (context, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final value = math.sin(
                            (_loadingController.value * 2 * math.pi) -
                                (index * 1.2),
                          );

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: brown.withValues(
                                alpha: 0.35 + ((value + 1) * 0.25),
                              ),
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _softCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ParticlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final particles = [
      (0.15, 0.28, 5.0),
      (0.82, 0.23, 4.0),
      (0.20, 0.72, 3.5),
      (0.87, 0.68, 5.0),
      (0.70, 0.85, 3.0),
      (0.35, 0.16, 3.5),
      (0.91, 0.43, 3.0),
      (0.08, 0.52, 4.0),
    ];

    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];

      final x = size.width * particle.$1;
      final baseY = size.height * particle.$2;
      final radius = particle.$3;

      final movement = math.sin((progress * 2 * math.pi) + i);

      final y = baseY + (movement * 13);

      paint.color = color.withValues(alpha: 0.25 + ((movement + 1) * 0.12));

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
