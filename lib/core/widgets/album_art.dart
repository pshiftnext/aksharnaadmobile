import 'package:flutter/material.dart';

import '../../data/models/media_item_model.dart';

/// Renders a track's cover art. In a real app, swap the [DecoratedBox]
/// gradient fallback for `Image.network(track.artUrl)` / `Image.asset`;
/// the gradient keeps this demo runnable with zero network calls and
/// still gives every track a distinct look via [Track.accent].
class AlbumArt extends StatelessWidget {
  final MediaItemModel track;
  final double size;
  final double radius;
  final bool glow;

  /// Hero tag to animate this art under, e.g. between the mini-player and
  /// the full player screen. Leave null to render as a plain widget with
  /// no Hero — required whenever more than one [AlbumArt] for the same
  /// track can be on screen at once (e.g. a list tile *and* the mini
  /// player), since Flutter forbids duplicate Hero tags in one subtree.
  final String? heroTag;

  const AlbumArt({
    super.key,
    required this.track,
    this.size = 56,
    this.radius = 14,
    this.glow = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final art = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: track.accent.map((value) => Color(value)).toList(),
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: track.accent
                      .map((value) => Color(value))
                      .toList()
                      .last
                      .withValues(alpha: 0.45),
                  blurRadius: 40,
                  spreadRadius: 2,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Icon(
          track.isVideo
              ? Icons.play_circle_fill_rounded
              : Icons.graphic_eq_rounded,
          color: Colors.white.withValues(alpha: 0.55),
          size: size * 0.36,
        ),
      ),
    );

    if (heroTag == null) return art;

    return Hero(
      tag: heroTag!,
      child: Material(color: Colors.transparent, child: art),
    );
  }
}
