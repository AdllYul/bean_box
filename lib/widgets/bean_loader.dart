import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Branded loading indicator: a spinning coffee bean (same shape as the
/// app icon). Used everywhere instead of CircularProgressIndicator.
class BeanLoader extends StatefulWidget {
  final double size;
  final Color? color;

  const BeanLoader({super.key, this.size = 48, this.color});

  @override
  State<BeanLoader> createState() => _BeanLoaderState();
}

class _BeanLoaderState extends State<BeanLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose(); // stop the ticker when the loader disappears
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;

    return Semantics(
      label: 'Loading',
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final turn = _controller.value * 2 * math.pi;
            // full spin + a gentle "breathing" scale
            final scale = 0.9 + 0.1 * math.sin(turn);
            return Transform.rotate(
              angle: turn,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: CustomPaint(painter: BeanPainter(color: color)),
        ),
      ),
    );
  }
}

/// Draws the coffee bean from the app icon: an oval with an S-shaped groove.
class BeanPainter extends CustomPainter {
  final Color color;

  const BeanPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final beanWidth = w * 0.56;
    final beanHeight = h * 0.78;

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-math.pi / 6); // tilted like the icon

    final bean = Rect.fromCenter(
      center: Offset.zero,
      width: beanWidth,
      height: beanHeight,
    );

    // The groove is "cut out" (BlendMode.clear) inside a layer,
    // so it shows the real background in light and dark mode.
    canvas.saveLayer(bean.inflate(2), Paint());
    canvas.drawOval(bean, Paint()..color = color);

    final groove = Path()
      ..moveTo(0, -beanHeight / 2)
      ..cubicTo(-beanWidth * 0.17, -beanHeight * 0.29,
          beanWidth * 0.19, -beanHeight * 0.10, 0, 0)
      ..cubicTo(-beanWidth * 0.19, beanHeight * 0.10,
          beanWidth * 0.17, beanHeight * 0.29, 0, beanHeight / 2);
    canvas.drawPath(
      groove,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, beanWidth * 0.08)
        ..strokeCap = StrokeCap.round
        ..blendMode = BlendMode.clear,
    );

    canvas.restore(); // layer
    canvas.restore(); // translate + rotate
  }

  @override
  bool shouldRepaint(BeanPainter oldDelegate) => oldDelegate.color != color;
}
