import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The core "glass" building block: a blurred, semi-transparent panel
/// with a hairline border and soft inner highlight. Every card, sheet,
/// and pill button in this UI is built from this one primitive so the
/// material language stays consistent.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final Color fillColor;
  final Color borderColor;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadows;

  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 24,
    this.fillColor = AppTheme.glassFill,
    this.borderColor = AppTheme.glassBorder,
    this.padding,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: fillColor,
            border: Border.all(color: borderColor, width: 1),
            boxShadow: shadows,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A small pill-shaped icon button rendered in the same glass material,
/// with a quick scale response on tap so controls feel physical.
class GlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? iconColor;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.iconColor,
  });

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GlassPanel(
          borderRadius: BorderRadius.circular(widget.size / 2),
          blurSigma: 18,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Icon(
              widget.icon,
              size: widget.size * 0.42,
              color: widget.iconColor ?? AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
