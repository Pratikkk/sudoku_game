import 'package:flutter/material.dart';
import 'dart:math' as math;

class ConfettiOverlayController extends State<ConfettiOverlay> {
  final List<_ConfettiParticle> _particles = [];
  bool _isPlaying = false;

  void play() {
    if (_isPlaying) return;
    setState(() {
      _isPlaying = true;
      _particles.clear();
      // Create 50 particles
      for (int i = 0; i < 50; i++) {
        _particles.add(_ConfettiParticle(
          x: math.Random().nextDouble(),
          color: _colors[math.Random().nextInt(_colors.length)],
          speed: 0.02 + math.Random().nextDouble() * 0.03,
          rotation: math.Random().nextDouble() * 2 * math.pi,
          rotationSpeed: (math.Random().nextDouble() - 0.5) * 0.2,
          size: 8.0 + math.Random().nextDouble() * 6.0,
        ));
      }
    });
  }

  static const List<Color> _colors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
    if (!_isPlaying) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: Listenable.merge(_particles),
      builder: (context, child) {
        for (final particle in _particles) {
          particle.update();
        }
        
        // Check if all particles are off screen
        if (_particles.every((p) => p.y > 1.2)) {
          Future.microtask(() {
            if (mounted) {
              setState(() {
                _isPlaying = false;
                _particles.clear();
              });
            }
          });
          return const SizedBox.shrink();
        }

        return IgnorePointer(
          child: CustomPaint(
            painter: _ConfettiPainter(_particles),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _ConfettiParticle extends ChangeNotifier {
  double x;
  double y = -0.1;
  final Color color;
  final double speed;
  double rotation;
  final double rotationSpeed;
  final double size;

  _ConfettiParticle({
    required this.x,
    required this.color,
    required this.speed,
    required this.rotation,
    required this.rotationSpeed,
    required this.size,
  });

  void update() {
    y += speed;
    rotation += rotationSpeed;
    notifyListeners();
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;

  _ConfettiPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final rect = Rect.fromCenter(
        center: Offset(particle.x * size.width, particle.y * size.height),
        width: particle.size,
        height: particle.size * 0.6,
      );

      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(particle.rotation);
      canvas.translate(-rect.center.dx, -rect.center.dy);

      final paint = Paint()..color = particle.color;
      canvas.drawRect(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => true;
}

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  State<ConfettiOverlay> createState() => ConfettiOverlayController();
}
