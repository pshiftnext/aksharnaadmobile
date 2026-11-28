import 'dart:ffi';
import 'dart:math' as math;

import 'package:akshar_naad/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/album_art.dart';
import '../../core/widgets/aurora_background.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/video_player_widget.dart';
import '../../data/models/media_item_model.dart';
import 'media_player_controller.dart';

class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({super.key});

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen>
    with TickerProviderStateMixin {
  late MediaPlayerController mediaPlayerController;
  MediaItemModel? mediaItemModel;
  VoidCallback? onPlayPause;
  ValueChanged<double>? onScrub;

  bool _shuffled = false;
  bool _repeat = false;

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();

    mediaPlayerController = Get.find<MediaPlayerController>();

    if (Get.arguments != null) {
      if (Get.arguments["mediaItem"] != null &&
          Get.arguments["mediaItem"] is MediaItemModel) {
        mediaItemModel = Get.arguments["mediaItem"];
      }

      if (Get.arguments["isPlaying"] != null &&
          Get.arguments["isPlaying"] is Bool) {
        mediaPlayerController.isPlaying.value = Get.arguments["isPlaying"];
      }

      if (Get.arguments["position"] != null &&
          Get.arguments["position"] is Double) {
        mediaPlayerController.position.value = Get.arguments["position"];
      }

      if (Get.arguments["isFromAsset"] != null &&
          Get.arguments["isFromAsset"] is bool) {
        mediaPlayerController.isFromAsset.value = Get.arguments["isFromAsset"];
      }

      if (Get.arguments["onPlayPause"] != null &&
          Get.arguments["onPlayPause"] is VoidCallback) {
        onPlayPause = Get.arguments["onPlayPause"];
      }

      if (Get.arguments["onScrub"] != null &&
          Get.arguments["onScrub"] is ValueChanged<double>) {
        onScrub = Get.arguments["onScrub"];
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((duration) {
      if (mediaItemModel == null) {
        Get.back();
      } else {
        debugPrint("isAsset: ${mediaPlayerController.isFromAsset.value}");
        if (!mediaPlayerController.isPlaying.value) {
          mediaPlayerController.play(mediaItemModel!.filePath,
              mediaPlayerController.isFromAsset.value);
        }
      }
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _togglePlay() {
    mediaPlayerController.isPlaying.value =
        !mediaPlayerController.isPlaying.value;

    mediaPlayerController.togglePlayPause();
    onPlayPause?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        colors: mediaItemModel!.accent.map((value) => Color(value)).toList(),
        blurSigma: 90,
        child: SafeArea(
          child: GetX<MediaPlayerController>(
            builder: (mpController) {
              return Column(
                children: [
                  _TopBar(mediaItemModel: mediaItemModel!),
                  const Spacer(),
                  if (mediaItemModel!.isVideo)
                    VideoPlayerWidget(player: mediaPlayerController.player)
                  else
                    _ArtStage(
                      mediaItemModel: mediaItemModel!,
                      isPlaying: mediaPlayerController.isPlaying.value,
                      spin: _spin,
                      pulse: _pulse,
                    ),
                  const SizedBox(height: 28),
                  Text(
                    mediaItemModel!.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  _Scrubber(
                    position: mediaPlayerController
                        .position.value.inMilliseconds
                        .toDouble(),
                    total:
                        mediaItemModel!.durationValue.inMilliseconds.toDouble(),
                    accent: mediaItemModel!.accent
                        .map((value) => Color(value))
                        .toList(),
                    onChanged: (duration) {
                      mediaPlayerController.seek(duration);
                    },
                    /*onChanged: (v) {
                      mediaPlayerController.seek(v);
                      //mediaPlayerController.position.value = Duration(milliseconds: v.toInt());
                      //onScrub?.call(v);
                    },*/
                  ),
                  const SizedBox(height: 20),
                  _TransportControls(
                    isPlaying: mediaPlayerController.isPlaying.value,
                    shuffled: _shuffled,
                    repeat: _repeat,
                    onPlayPause: _togglePlay,
                    onShuffle: () => setState(() => _shuffled = !_shuffled),
                    onRepeat: () => setState(() => _repeat = !_repeat),
                    onNext: () {},
                    onPrev: () {},
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final MediaItemModel mediaItemModel;

  const _TopBar({required this.mediaItemModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.keyboard_arrow_down_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Playing from',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  mediaItemModel.isVideo ? 'Popular · music video' : 'Popular',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          GlassIconButton(icon: Icons.more_horiz_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _ArtStage extends StatelessWidget {
  final MediaItemModel mediaItemModel;
  final bool isPlaying;
  final AnimationController spin;
  final AnimationController pulse;

  const _ArtStage({
    required this.mediaItemModel,
    required this.isPlaying,
    required this.spin,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.68;
    return AnimatedBuilder(
      animation: Listenable.merge([spin, pulse]),
      builder: (context, child) {
        final glow = isPlaying ? 0.35 + 0.25 * pulse.value : 0.2;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: mediaItemModel.accent
                      .map((value) => Color(value))
                      .toList()
                      .last
                      .withValues(alpha: glow),
                  blurRadius: 60,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: Transform.rotate(
              angle: isPlaying ? spin.value * 2 * math.pi : 0,
              child: AlbumArt(
                track: mediaItemModel,
                size: size,
                radius: 24,
                heroTag: 'art-${mediaItemModel.title}',
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Scrubber extends StatefulWidget {
  final double position;
  final double total;
  final List<Color> accent;
  final ValueChanged<double> onChanged;

  const _Scrubber({
    required this.position,
    required this.total,
    required this.accent,
    required this.onChanged,
  });

  @override
  State<_Scrubber> createState() => _ScrubberState();
}

class _ScrubberState extends State<_Scrubber> {
  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final totalSeconds = widget.total / 1000.0;

    if (totalSeconds <= 0) {
      return const SizedBox.shrink();
    }

    final playerSeconds = widget.position / 1000.0;
    final sliderValue = (_dragValue ?? playerSeconds).clamp(0.0, totalSeconds);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: widget.accent.last,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              thumbColor: Colors.white,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              min: 0.0,
              max: totalSeconds,
              value: sliderValue,
              onChangeStart: (value) {
                setState(() {
                  _dragValue = value;
                });
              },
              onChanged: (value) {
                setState(() {
                  _dragValue = value;
                });
              },
              onChangeEnd: (value) {
                final duration = Duration(milliseconds: (value * 1000).round());
                widget.onChanged(duration.inSeconds.toDouble());

                setState(() {
                  _dragValue = null;
                });
              },
            ),
            /*Slider( min: 0,
                max: total > 0 ? total.toDouble() : 1,
                value: position.clamp(
                  0,
                  total > 0 ? total : 1,
                ).toDouble(), onChanged: onChanged),*/
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _fmt(Duration(milliseconds: widget.position.toInt())),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  _fmt(Duration(milliseconds: widget.total.toInt())),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransportControls extends StatelessWidget {
  final bool isPlaying;
  final bool shuffled;
  final bool repeat;
  final VoidCallback onPlayPause;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  const _TransportControls({
    required this.isPlaying,
    required this.shuffled,
    required this.repeat,
    required this.onPlayPause,
    required this.onShuffle,
    required this.onRepeat,
    required this.onNext,
    required this.onPrev,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlassIconButton(
          icon: Icons.shuffle_rounded,
          size: 40,
          iconColor: shuffled ? AppTheme.textPrimary : AppTheme.textTertiary,
          onTap: onShuffle,
        ),
        const SizedBox(width: 14),
        GlassIconButton(
          icon: Icons.skip_previous_rounded,
          size: 48,
          onTap: onPrev,
        ),
        const SizedBox(width: 18),
        _PlayPauseButton(isPlaying: isPlaying, onTap: onPlayPause),
        const SizedBox(width: 18),
        GlassIconButton(icon: Icons.skip_next_rounded, size: 48, onTap: onNext),
        const SizedBox(width: 14),
        GlassIconButton(
          icon: Icons.repeat_rounded,
          size: 40,
          iconColor: repeat ? AppTheme.textPrimary : AppTheme.textTertiary,
          onTap: onRepeat,
        ),
      ],
    );
  }
}

class _PlayPauseButton extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback onTap;

  const _PlayPauseButton({required this.isPlaying, required this.onTap});

  @override
  State<_PlayPauseButton> createState() => _PlayPauseButtonState();
}

class _PlayPauseButtonState extends State<_PlayPauseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        child: GlassPanel(
          borderRadius: BorderRadius.circular(38),
          fillColor: AppTheme.glassFillStrong,
          child: SizedBox(
            width: 76,
            height: 76,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: RotationTransition(
                  turns: Tween(begin: 0.85, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: Icon(
                widget.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                key: ValueKey(widget.isPlaying),
                size: 34,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/*class _BottomActions extends StatelessWidget {
  final bool liked;
  final VoidCallback onLike;
  const _BottomActions({required this.liked, required this.onLike});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: BorderRadius.circular(30),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LikeButton(liked: liked, onTap: onLike),
          const SizedBox(width: 22),
          Icon(Icons.playlist_add_rounded, color: AppTheme.textSecondary),
          const SizedBox(width: 22),
          Icon(Icons.ios_share_rounded, color: AppTheme.textSecondary, size: 20),
          const SizedBox(width: 22),
          Icon(Icons.queue_music_rounded, color: AppTheme.textSecondary),
        ],
      ),
    );
  }
}

class _LikeButton extends StatefulWidget {
  final bool liked;
  final VoidCallback onTap;
  const _LikeButton({required this.liked, required this.onTap});

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onTap();
        _controller.forward(from: 0);
      },
      child: ScaleTransition(
        scale: TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 60),
        ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
        child: Icon(
          widget.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: widget.liked ? AppTheme.danger : AppTheme.textSecondary,
        ),
      ),
    );
  }
}*/
