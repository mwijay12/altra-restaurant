import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1250));
  late final Animation<double> _mark = CurvedAnimation(parent: _intro, curve: Curves.easeOutBack);
  late final Animation<double> _fade = CurvedAnimation(parent: _intro, curve: const Interval(.18, 1, curve: Curves.easeOutCubic));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _timer = Timer(const Duration(milliseconds: 2050), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: const LoginScreen()),
      ));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171715), Color(0xFF24211E), Color(0xFF3C2419)]))),
          Positioned(top: -100, right: -70, child: _GlowOrb(color: AltraColors.orange.withOpacity(.18), size: 330)),
          Positioned(bottom: -140, left: -70, child: _GlowOrb(color: const Color(0xFFFFB17D).withOpacity(.12), size: 360)),
          Positioned.fill(child: IgnorePointer(child: AnimatedBuilder(animation: _intro, builder: (context, _) => CustomPaint(painter: _AsciiFieldPainter(_intro.value))))),
          Center(
            child: AnimatedBuilder(
              animation: _intro,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: _mark.value,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(color: AltraColors.orange, borderRadius: BorderRadius.circular(27), boxShadow: [BoxShadow(color: AltraColors.orange.withOpacity(.38), blurRadius: 38, spreadRadius: 1)]),
                      child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 43, fontWeight: FontWeight.w900, letterSpacing: -4))),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Opacity(opacity: _fade.value, child: const Text('ALTRA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: 5))),
                  const SizedBox(height: 8),
                  Opacity(opacity: _fade.value, child: Text('RESTAURANT STUDIO', style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 42),
                  SizedBox(width: 112, child: ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(minHeight: 3, value: _intro.value, backgroundColor: Colors.white.withOpacity(.12), valueColor: const AlwaysStoppedAnimation(AltraColors.orange)))),
                ],
              ),
            ),
          ),
          Positioned(bottom: 28, left: 0, right: 0, child: Center(child: Text('BOLD FLAVOUR. BETTER FLOW.', style: TextStyle(color: Colors.white.withOpacity(.36), fontSize: 9, letterSpacing: 2.2, fontWeight: FontWeight.w600)))),
        ],
      ),
    );
  }
}

class _AsciiFieldPainter extends CustomPainter {
  _AsciiFieldPainter(this.progress);
  final double progress;
  static const _glyphs = ' .,:;+=xX0#@';

  @override
  void paint(Canvas canvas, Size size) {
    const cellWidth = 15.0;
    const rowHeight = 28.0;
    final columns = (size.width / cellWidth).ceil();
    final rows = (size.height / rowHeight).ceil();
    for (var row = 0; row < rows; row++) {
      final spans = <InlineSpan>[];
      for (var column = 0; column < columns; column++) {
        final x = column * cellWidth;
        final y = row * rowHeight;
        final nx = (x / size.width) * 2 - 1;
        final ny = (y / size.height) * 2 - 1;
        final centerGlow = math.max(0.0, 1 - math.sqrt(nx * nx + (ny + .22) * (ny + .22)) * 1.15).toDouble();
        final wave = (math.sin(nx * 4 + progress * 2.1 + ny * 2) + 1) * .5;
        final level = ((centerGlow * .62 + wave * centerGlow * .25) * progress).toDouble();
        final charIndex = ((level * (_glyphs.length - 1)).round()).clamp(0, _glyphs.length - 1).toInt();
        spans.add(TextSpan(text: _glyphs[charIndex], style: TextStyle(color: const Color(0xFFFFA36E).withOpacity(level * .24), fontFamily: 'monospace', fontSize: 12, height: 1, letterSpacing: 1)));
      }
      final painter = TextPainter(text: TextSpan(children: spans), textDirection: TextDirection.ltr, maxLines: 1)..layout(maxWidth: size.width + cellWidth);
      painter.paint(canvas, Offset(0, row * rowHeight));
    }
  }

  @override
  bool shouldRepaint(covariant _AsciiFieldPainter oldDelegate) => oldDelegate.progress != progress;
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, color.withOpacity(0)]))));
}
