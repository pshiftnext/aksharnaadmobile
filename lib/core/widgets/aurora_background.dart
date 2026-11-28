import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A slow, looping field of soft blurred color blobs behind an
/// almost-black base. This is what gives the glass panels above it
/// something colorful and alive to refract, like the reference art.
///
/// Motion is intentionally slow and continuous (not triggered by
/// interaction) so it reads as ambient atmosphere, not a distraction.
class AuroraBackground extends StatefulWidget {
  final List<Color> colors;
  final double blurSigma;
  final Widget? child;

  const AuroraBackground({
    super.key,
    required this.colors,
    this.blurSigma = 70,
    this.child,
  });

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: AppTheme.base),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value * 2 * math.pi;
              return Stack(
                children: List.generate(widget.colors.length, (i) {
                  final phase = t + (i * (2 * math.pi / widget.colors.length));
                  return _blob(
                    color: widget.colors[i],
                    dx: math.sin(phase) * 0.28,
                    dy: math.cos(phase * 0.8) * 0.22,
                    scale: 1 + 0.08 * math.sin(phase * 1.3),
                    index: i,
                  );
                }),
              );
            },
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: widget.blurSigma,
                sigmaY: widget.blurSigma,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          // Gentle vignette so foreground content stays legible.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0, 0.4, 1],
                ),
              ),
            ),
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }

  Widget _blob({
    required Color color,
    required double dx,
    required double dy,
    required double scale,
    required int index,
  }) {
    final anchors = [
      const Alignment(-0.7, -0.8),
      const Alignment(0.8, -0.4),
      const Alignment(-0.5, 0.9),
      const Alignment(0.6, 0.8),
    ];
    final anchor = anchors[index % anchors.length];
    return Align(
      alignment: Alignment(anchor.x + dx, anchor.y + dy),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}
