import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../quiz_data.dart';
import 'splash_screen.dart';

class ResultScreen extends StatefulWidget {
  final int resultKey;
  final List<int> answerCounts;

  const ResultScreen({
    super.key,
    required this.resultKey,
    required this.answerCounts,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealController;
  late AnimationController _particleController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;

  late Animation<double> _emojiScale;
  late Animation<double> _emojiRotate;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _descFade;
  late Animation<double> _traitsFade;
  late Animation<double> _barsFade;

  PersonalityResult get result => personalityResults[widget.resultKey]!;

  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();

    // Generate particles
    final rng = math.Random();
    for (int i = 0; i < 30; i++) {
      _particles.add(_Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble() * 0.6,
        size: rng.nextDouble() * 8 + 4,
        speed: rng.nextDouble() * 0.4 + 0.2,
        angle: rng.nextDouble() * math.pi * 2,
        color: [
          result.color,
          result.secondaryColor,
          Colors.white,
        ][rng.nextInt(3)],
        delay: rng.nextDouble(),
      ));
    }

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _emojiScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );

    _emojiRotate = Tween<double>(begin: -0.3, end: 0).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
      ),
    );

    _titleFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _descFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.5, 0.75, curve: Curves.easeOut),
      ),
    );

    _traitsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.65, 0.85, curve: Curves.easeOut),
      ),
    );

    _barsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
      ),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      _revealController.forward();
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _particleController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0F0C29),
              result.color.withOpacity(0.3),
              const Color(0xFF24243E),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Particle background
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ParticlePainter(
                    particles: _particles,
                    progress: _particleController.value,
                  ),
                  size: Size.infinite,
                );
              },
            ),

            // Large glow behind emoji
            Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: _emojiScale,
                  builder: (context, _) => Opacity(
                    opacity: _emojiScale.value * 0.5,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            result.color.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  children: [
                    // Emoji hero
                    AnimatedBuilder(
                      animation: Listenable.merge(
                          [_emojiScale, _emojiRotate, _floatController]),
                      builder: (context, _) {
                        return Transform.translate(
                          offset: Offset(
                              0,
                              Tween<double>(begin: -8, end: 8)
                                  .evaluate(CurvedAnimation(
                                    parent: _floatController,
                                    curve: Curves.easeInOut,
                                  ))),
                          child: Transform.rotate(
                            angle: _emojiRotate.value,
                            child: Transform.scale(
                              scale: _emojiScale.value,
                              child: Container(
                                width: 130,
                                height: 130,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      result.color,
                                      result.secondaryColor,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: result.color.withOpacity(0.5),
                                      blurRadius: 32,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    result.emoji,
                                    style: const TextStyle(fontSize: 60),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 8),

                    // "You are..." label
                    FadeTransition(
                      opacity: _titleFade,
                      child: Text(
                        'You are...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Result type title
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, child) {
                            return ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                begin: Alignment(
                                    -1.5 + _shimmerController.value * 3.5, 0),
                                end: Alignment(
                                    -0.5 + _shimmerController.value * 3.5, 0),
                                colors: [
                                  result.color,
                                  Colors.white,
                                  result.secondaryColor,
                                  result.color,
                                ],
                              ).createShader(bounds),
                              child: Text(
                                result.type,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Strength badge
                    FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: result.color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: result.color.withOpacity(0.5),
                          ),
                        ),
                        child: Text(
                          '⚡ ${result.strength}',
                          style: TextStyle(
                            color: result.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Description card
                    FadeTransition(
                      opacity: _descFade,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Text(
                          result.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Traits
                    FadeTransition(
                      opacity: _traitsFade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Traits',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: result.traits.asMap().entries.map((e) {
                              return _TraitChip(
                                label: e.value,
                                color: result.color,
                                delay: Duration(milliseconds: e.key * 80),
                                revealController: _revealController,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Score breakdown
                    FadeTransition(
                      opacity: _barsFade,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Personality Breakdown',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...[
                              ('🧠 Thinker', 0, const Color(0xFF6C63FF)),
                              ('💛 Connector', 1, const Color(0xFFFF6B6B)),
                              ('🌟 Adventurer', 2, const Color(0xFFFFBE0B)),
                              ('👑 Leader', 3, const Color(0xFF06D6A0)),
                            ].map((entry) {
                              final pct =
                                  widget.answerCounts[entry.$2] / quizQuestions.length;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ScoreBar(
                                  label: entry.$1,
                                  percent: pct,
                                  color: entry.$3,
                                  isWinner: entry.$2 == widget.resultKey,
                                  parentController: _revealController,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Retake button
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          PageRouteBuilder(
                            transitionDuration:
                                const Duration(milliseconds: 600),
                            pageBuilder: (_, animation, __) => FadeTransition(
                              opacity: animation,
                              child: const SplashScreen(),
                            ),
                          ),
                          (route) => false,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 58,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            colors: [result.color, result.secondaryColor],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: result.color.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🔄  Retake Quiz',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraitChip extends StatelessWidget {
  final String label;
  final Color color;
  final Duration delay;
  final AnimationController revealController;

  const _TraitChip({
    required this.label,
    required this.color,
    required this.delay,
    required this.revealController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;
  final bool isWinner;
  final AnimationController parentController;

  const _ScoreBar({
    required this.label,
    required this.percent,
    required this.color,
    required this.isWinner,
    required this.parentController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isWinner ? Colors.white : Colors.white.withOpacity(0.6),
                    fontSize: 14,
                    fontWeight:
                        isWinner ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                if (isWinner) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'YOU',
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              '${(percent * 100).round()}%',
              style: TextStyle(
                color: isWinner ? color : Colors.white.withOpacity(0.5),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: isWinner ? 8 : 6,
                backgroundColor: Colors.white.withOpacity(0.08),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isWinner ? color : color.withOpacity(0.5),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Particle system
class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double angle;
  final Color color;
  final double delay;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.angle,
    required this.color,
    required this.delay,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _ParticlePainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = (progress + p.delay) % 1.0;
      final x = p.x * size.width + math.cos(p.angle + t * math.pi * 2) * 30 * p.speed;
      final y = p.y * size.height + math.sin(t * math.pi * 2) * 20 * p.speed - t * size.height * 0.05;
      final opacity = (math.sin(t * math.pi)).clamp(0.0, 1.0) * 0.5;

      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), p.size * (1 - t * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
