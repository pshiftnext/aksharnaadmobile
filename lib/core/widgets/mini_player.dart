import 'package:flutter/material.dart';
import '../../data/models/media_item_model.dart';
import '../theme/app_theme.dart';
import 'album_art.dart';
import 'glass_panel.dart';

/// The collapsed player, docked above the bottom nav / list. Tapping it
/// pushes the full [PlayerScreen] using a shared-element (Hero) transition
/// on the album art so the two screens feel like one continuous surface.
class MiniPlayer extends StatelessWidget {
  final MediaItemModel mediaItemModel;
  final bool isPlaying;
  final double progress; // 0..1
  final VoidCallback onTap;
  final VoidCallback onPlayPause;

  const MiniPlayer({
    super.key,
    required this.mediaItemModel,
    required this.isPlaying,
    required this.progress,
    required this.onTap,
    required this.onPlayPause,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassPanel(
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                AlbumArt(track: mediaItemModel, size: 44, radius: 11, heroTag: 'art-${mediaItemModel.title}'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        mediaItemModel.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _MiniPlayPause(isPlaying: isPlaying, onTap: onPlayPause),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 3,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Container(color: Colors.white.withValues(alpha: 0.12)),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress.clamp(0, 1)),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          builder: (context, value, _) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: constraints.maxWidth * value,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: mediaItemModel.accent.map((value) => Color(value)).toList()),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPlayPause extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onTap;
  const _MiniPlayPause({required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.glassFillStrong,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            key: ValueKey(isPlaying),
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}
