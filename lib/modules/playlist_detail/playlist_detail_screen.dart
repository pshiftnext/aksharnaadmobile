import 'package:akshar_naad/core/constants/app_assets.dart';
import 'package:akshar_naad/core/theme/app_theme.dart';
import 'package:akshar_naad/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:overlay_loader_with_app_icon/overlay_loader_with_app_icon.dart';

import '../../core/utils/helpers.dart';
import '../../core/widgets/album_art.dart';
import '../../core/widgets/aurora_background.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/mini_player.dart';
import '../../data/models/media_item_model.dart';
import '../player/media_player_controller.dart';
import 'playlist_detail_controller.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({super.key});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late PlaylistDetailController playlistDetailController;
  late MediaPlayerController mediaPlayerController;

  @override
  void initState() {
    super.initState();

    playlistDetailController = Get.find<PlaylistDetailController>();
    mediaPlayerController = Get.find<MediaPlayerController>();
    _entrance = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: 480 + playlistDetailController.mediaItems.length * 55,
      ),
    )..forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        Get.back(result: true);
      },
      child: Scaffold(
        body: AuroraBackground(
          colors: playlistDetailController.currentMediaItemModel.value.accent
              .map((value) => Color(value))
              .toList(),
          child: SafeArea(
            child: Obx(
              () => OverlayLoaderWithAppIcon(
                isLoading: playlistDetailController.isImporting.value,
                appIcon: Image.asset("assets/images/ic_launcher.png"),
                borderRadius: 10,
                overlayOpacity: 0.5,
                circularProgressColor: ThemeData().primaryColorDark,
                appIconSize: 80,
                child: Column(
                  children: [
                    _Header(
                      title: playlistDetailController.playlist.name,
                      subtitle:
                          '${playlistDetailController.playlist.items.length} tracks · shuffled for you',
                      icon: getIconData(
                        playlistDetailController.playlist.iconCodePoint,
                      ),
                      heroTag: "",
                      //widget.headerHeroTag,
                      playlistDetailController: playlistDetailController,
                      isFromAsset: playlistDetailController.playlist.isFromAsset,
                    ),
                    Expanded(
                      child: GetX<PlaylistDetailController>(
                        builder: (pdController) {
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                            itemCount:
                                playlistDetailController.mediaItems.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final currentMedia =
                                  playlistDetailController.mediaItems[i];
                              final start =
                                  (i /
                                      playlistDetailController
                                          .mediaItems
                                          .length) *
                                  0.6;
                              final end = (start + 0.4).clamp(0.0, 1.0);
                              final anim = CurvedAnimation(
                                parent: _entrance,
                                curve: Interval(
                                  start,
                                  end,
                                  curve: Curves.easeOutCubic,
                                ),
                              );
                              return FadeTransition(
                                opacity: anim,
                                child: SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, 0.08),
                                    end: Offset.zero,
                                  ).animate(anim),
                                  child: _MediaTile(
                                    mediaItem: currentMedia,
                                    selected:
                                        currentMedia.title ==
                                        playlistDetailController
                                            .currentMediaItemModel
                                            .value
                                            .title,
                                    onTap: () => _openPlayer(currentMedia),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    GetX<PlaylistDetailController>(
                      builder: (pdController) {
                        return Visibility(
                          visible: playlistDetailController
                              .currentMediaItemModel
                              .value
                              .id
                              .isNotEmpty,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            child: MiniPlayer(
                              mediaItemModel: playlistDetailController
                                  .currentMediaItemModel
                                  .value,
                              isPlaying:
                                  playlistDetailController.isPlaying.value,
                              progress: mediaPlayerController.duration.value.inMilliseconds > 0
                                  ? mediaPlayerController.position.value.inMilliseconds / mediaPlayerController.duration.value.inMilliseconds
                                  : 0.0,
                              onTap: () => _openPlayer(playlistDetailController.currentMediaItemModel.value),
                              onPlayPause: () {
                                mediaPlayerController.togglePlayPause();
                                playlistDetailController.isPlaying.value =
                                !playlistDetailController.isPlaying.value;
                              }
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openPlayer([MediaItemModel? mediaItem]) async {
    if (mediaItem != null) {
      playlistDetailController.currentMediaItemModel.value = mediaItem;
      //playlistDetailController.isPlaying.value = true;
      //playlistDetailController.progress.value = 0;

      debugPrint("isAsset: ${playlistDetailController.playlist.isFromAsset}");

      final result = Get.toNamed(
        Routes.mediaPlayerScreen,
        arguments: {
          "mediaItem": playlistDetailController.currentMediaItemModel.value,
          "isPlaying": playlistDetailController.isPlaying.value,
          "isFromAsset":playlistDetailController.playlist.isFromAsset,
          "progress": playlistDetailController.progress.value,
          "onPlayPause": () {
            playlistDetailController.isPlaying.value =
                !playlistDetailController.isPlaying.value;
          },
          "onScrub": (v) {
            playlistDetailController.progress.value = v;
          },
        },
      );
      if (result != null) {
        setState(() {});
      }
    }
  }
}

class _Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? heroTag;
  final PlaylistDetailController playlistDetailController;
  final bool isFromAsset;

  const _Header({
    required this.title,
    required this.subtitle,
    this.icon,
    this.heroTag,
    required this.playlistDetailController,
    required this.isFromAsset
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.chevron_left_rounded,
            size: 40,
            onTap: () => Get.back(result: true),
          ),
          Expanded(
            child: Column(
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          isFromAsset ? SizedBox.shrink() : PopupMenuButton<String>(
            icon: const Icon(Icons.add),
            onSelected: (value) {
              switch (value) {
                case 'Audio':
                  playlistDetailController.addAudio();
                  break;

                case 'Video':
                  playlistDetailController.addVideo();
                  break;
              }
            },
            itemBuilder: (context) {
              return [
                const PopupMenuItem(
                  value: 'Audio',
                  child: Row(
                    children: [
                      Icon(Icons.audio_file_outlined),
                      SizedBox(width: 12),
                      Text('Audio'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'Video',
                  child: Row(
                    children: [
                      Icon(Icons.video_file),
                      SizedBox(width: 12),
                      Text('Video'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  final MediaItemModel mediaItem;
  final bool selected;
  final VoidCallback onTap;

  const _MediaTile({
    required this.mediaItem,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        child: GlassPanel(
          borderRadius: BorderRadius.circular(18),
          blurSigma: 16,
          fillColor: selected ? AppTheme.glassFillStrong : AppTheme.glassFill,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              AlbumArt(track: mediaItem, size: 52, radius: 13),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mediaItem.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        /*if (mediaItem.isVideo) ...[
                          Icon(Icons.play_circle_outline_rounded,
                              size: 13, color: AppTheme.textTertiary),
                          const SizedBox(width: 4),
                          Text('${(mediaItem.mediaCount / 1000).toStringAsFixed(1)}K',
                              style: Theme.of(context).textTheme.bodySmall),
                          const Text(' · ', style: TextStyle(color: AppTheme.textTertiary)),
                        ],*/
                        Text(
                          formatDuration(mediaItem.durationValue),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Text(
                          ' · ',
                          style: TextStyle(color: AppTheme.textTertiary),
                        ),
                        /*Flexible(
                          child: Text(
                            mediaItem.artist,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),*/
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: AppTheme.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
