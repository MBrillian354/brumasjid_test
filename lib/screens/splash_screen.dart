import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  // Make splash duration configurable
  final Duration _splashDuration = const Duration(seconds: 5);
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // Setup animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    // Navigate after splash duration
    _navigationTimer = Timer(_splashDuration, () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    });
  }

  @override
  void dispose() {
    // Cancel any pending navigation timer to avoid leaks if widget disposes early
    _navigationTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1a2844),
              const Color(0xFF2d5a6f),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Glitter particles background
            const GlitterParticles(),
            // Main content
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: _buildSplashCard(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplashCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.blue.shade50,
              ],
            ),
          ),
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              SizedBox(
                width: 200,
                height: 200,
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Glitter particles effect
class GlitterParticles extends StatefulWidget {
  const GlitterParticles({super.key});

  @override
  State<GlitterParticles> createState() => _GlitterParticlesState();
}

class _GlitterParticlesState extends State<GlitterParticles>
    with TickerProviderStateMixin {
  late List<GlitterParticle> particles;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _initializeParticles();
  }

  void _initializeParticles() {
    final random = Random();
    particles = List.generate(
      30,
      (index) => GlitterParticle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 3 + 1,
        duration: Duration(milliseconds: 2000 + random.nextInt(2000)),
        delay: Duration(milliseconds: random.nextInt(2000)),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: GlitterPainter(
            particles: particles,
            animationValue: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class GlitterParticle {
  final double x;
  final double y;
  final double size;
  final Duration duration;
  final Duration delay;

  GlitterParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.duration,
    required this.delay,
  });
}

class GlitterPainter extends CustomPainter {
  final List<GlitterParticle> particles;
  final double animationValue;

  GlitterPainter({
    required this.particles,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Calculate particle position based on animation
      final delayProgress = particle.delay.inMilliseconds /
          (particle.delay.inMilliseconds + particle.duration.inMilliseconds);
      final currentAnimation = (animationValue - delayProgress).clamp(0.0, 1.0);

      if (currentAnimation > 0) {
        final progress = currentAnimation /
            (particle.duration.inMilliseconds /
                (particle.delay.inMilliseconds +
                    particle.duration.inMilliseconds));

        // Floating up animation
        final particleY =
            particle.y - (progress * 0.5); // Float up during animation
        final opacity = (1 - (progress - 0.7).clamp(0.0, 1.0) / 0.3)
            .clamp(0.0, 1.0); // Fade out at end

        // Twinkling effect
        final twinkle = (sin(progress * pi * 4) + 1) / 2;

        final paint = Paint()
          ..color = Color(0xFFD4A574)
              .withOpacity(opacity * twinkle * 0.8); // Gold glitter
        final flickerSize = particle.size * (0.5 + twinkle * 0.5);

        canvas.drawCircle(
          Offset(particle.x * size.width, particleY * size.height),
          flickerSize,
          paint,
        );

        // Add a glow effect
        final glowPaint = Paint()
          ..color = Color(0xFFD4A574).withOpacity(opacity * twinkle * 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

        canvas.drawCircle(
          Offset(particle.x * size.width, particleY * size.height),
          flickerSize * 2,
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(GlitterPainter oldDelegate) => true;
}

