import 'dart:math' as math;

import 'package:akshar_naad/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_assets.dart';
import '../../core/widgets/aurora_background.dart';
import '../../core/widgets/color_picker/multi_color_picker.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/icon_picker/icon_picker.dart';
import '../../data/models/playlist_model.dart';
import 'home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entrance;
  late HomeController homeController;
  List<Color> playlistModelColors = [];
  IconData? selectedIcon;

  @override
  void initState() {
    super.initState();

    homeController = Get.find<HomeController>();

    _entrance = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: 500 + homeController.playlists.length * 60,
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
    final ambient = [
      for (final c in homeController.playlists.take(4))
        c.accent.map((value) => Color(value)).toList().first,
    ];

    return Obx(() {
      final editing = homeController.isEditing.value;
      return PopScope(
        canPop: !editing,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && homeController.isEditing.value) {
            homeController.exitEditMode();
          }
        },
        child: Scaffold(
          body: AuroraBackground(
            colors: ambient,
            blurSigma: 90,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Obx(
                            () => Text(
                              homeController.isEditing.value
                                  ? 'Edit Naad'
                                  : 'Naad Categories',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                        GlassIconButton(
                          icon: Icons.search_rounded,
                          size: 42,
                          onTap: () {},
                        ),
                        Obx(
                          () => TextButton(
                            onPressed: () {
                              if (homeController.isEditing.value) {
                                homeController.exitEditMode();
                              } else {
                                homeController.enterEditMode();
                              }
                            },
                            child: Text(
                              homeController.isEditing.value ? 'Done' : 'Edit',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GetX<HomeController>(
                      builder: (hController) {
                        final editing = homeController.isEditing.value;
                        return homeController.playlists.isNotEmpty
                            ? GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 16, 20, 24),
                                itemCount: homeController.playlists.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: 0.92,
                                ),
                                itemBuilder: (context, i) {
                                  final playlistModel =
                                      homeController.playlists[i];
                                  // Two-column stagger: left/right pair share a wave,
                                  // rows cascade downward for a pleasant diagonal reveal.
                                  final row = i ~/ 2;
                                  final totalRows =
                                      (homeController.playlists.length / 2)
                                          .ceil();
                                  final start = (row / totalRows) * 0.65;
                                  final end = (start + 0.4).clamp(0.0, 1.0);
                                  final anim = CurvedAnimation(
                                    parent: _entrance,
                                    curve: Interval(
                                      start,
                                      end,
                                      curve: Curves.easeOutBack,
                                    ),
                                  );

                                  /* return FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween(
                                        begin: 0.85,
                                        end: 1.0,
                                      ).animate(anim),
                                      child: EditableGridItem(
                                        key: ValueKey(playlistModel),
                                        title: playlistModel.name,
                                        icon: getIconData(playlistModel.iconCodePoint),
                                        isEditing: editing,
                                        onLongPress: homeController.enterEditMode,
                                        onDelete: () =>
                                            _confirmDelete(context, i),
                                        onTap: () {
                                          if (!editing) {
                                            // Open the selected category here.
                                            debugPrint('Selected: $playlistModel');
                                          }
                                        },
                                      ),
                                    ),
                                  );*/

                                  return FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween(
                                        begin: 0.85,
                                        end: 1.0,
                                      ).animate(anim),
                                      child: _CategoryCard(
                                        playListModel: playlistModel,
                                        onTap: () => homeController
                                            .openPlaylist(playlistModel),
                                        isEditing: editing,
                                        onLongPress:
                                            homeController.enterEditMode,
                                        onDelete: () =>
                                            _confirmDelete(context, i),
                                      ),
                                    ),
                                  );
                                },
                              )
                            : _EmptyState(
                                onCreate: () => _showPlaylistDialog());
                      },
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showPlaylistDialog(),
            icon: const Icon(Icons.add),
            label: const Text('New Naad List'),
          ),
        ),
      );
    });
  }

  void _showPlaylistDialog({PlaylistModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final hindiNameCtrl = TextEditingController(
      text: existing?.hindiName ?? '',
    );
    final gujaratiNameCtrl = TextEditingController(
      text: existing?.gujaratiName ?? '',
    );
    if (existing != null) {
      if (existing.iconCodePoint > 0) {
        selectedIcon = getIconData(existing.iconCodePoint);
      }
      if (existing.accent.isNotEmpty) {
        playlistModelColors =
            existing.accent.map((value) => Color(value)).toList();
      }
    }

    Get.defaultDialog(
      barrierDismissible: true,
      title: existing == null ? 'New Naad List' : 'Edit Naad List',
      content: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconPicker(
                initialIcon: selectedIcon,
                onChanged: (icon) {
                  selectedIcon = icon;
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Naad List Name'),
                autofocus: true,
              ),
              const SizedBox(height: 8),
              /*TextField(
                controller: hindiNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Naad List Hindi Name',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: gujaratiNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Naad List Gujarati Name',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 8),*/
              MultiColorPicker(
                maxColors: 3,
                initialColors: playlistModelColors,
                onChanged: (colors) {
                  playlistModelColors = colors;
                },
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
      textConfirm: existing == null ? 'Create' : 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        if (nameCtrl.text.trim().isEmpty) return;
        if (existing == null) {
          await homeController.createPlaylist(
            name: nameCtrl.text,
            hindiName: hindiNameCtrl.text,
            gujaratiName: gujaratiNameCtrl.text,
            icon: selectedIcon ?? Icons.new_releases_outlined,
            accent: (playlistModelColors.isNotEmpty
                    ? playlistModelColors
                    : const [
                        Color(0xFF1F5C6B),
                        Color(0xFF37D2C0),
                      ])
                .map((e) => e.value)
                .toList(),
          );
        } else {
          await homeController.renamePlaylist(
            existing,
            newName: nameCtrl.text,
            newHindiName: hindiNameCtrl.text,
            newGujaratiName: gujaratiNameCtrl.text,
            newIcon: selectedIcon ?? Icons.new_releases_outlined,
            newAccent: playlistModelColors.map((color) => color.value).toList(),
          );
        }
        Get.back();
      },
    );
  }

  void _confirmDelete(BuildContext context, int index) {
    final selectedNaad = homeController.playlists[index];

    Get.dialog(
      AlertDialog(
        title: const Text('Delete category?'),
        content: Text('Do you want to delete "$selectedNaad"?'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              homeController.deletePlaylist(selectedNaad);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.queue_music, size: 72, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('No Naad List yet', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onCreate,
            child: const Text('Create your first Naad List'),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final PlaylistModel playListModel;
  final bool isEditing;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.playListModel,
    required this.isEditing,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
  }

  @override
  void didUpdateWidget(covariant _CategoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isEditing && !oldWidget.isEditing) {
      _shakeController.repeat(reverse: true);
    } else if (!widget.isEditing && oldWidget.isEditing) {
      _shakeController.stop();
      _shakeController.value = 0;
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playlistModel = widget.playListModel;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.isEditing ? () {} : widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final angle = widget.isEditing
              ? math.sin(_shakeController.value * math.pi * 2) * 0.035
              : 0.0;

          return Transform.rotate(
            angle: angle,
            child: child,
          );
        },
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            AnimatedScale(
              scale: _pressed ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              child: GlassPanel(
                borderRadius: BorderRadius.circular(22),
                blurSigma: 18,
                padding: const EdgeInsets.all(16),
                shadows: [
                  BoxShadow(
                    color: playlistModel.accent
                        .map((value) => Color(value))
                        .toList()
                        .last
                        .withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: 'cat-icon-${playlistModel.name}',
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: 52,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: playlistModel.accent
                                  .map((value) => Color(value))
                                  .toList(),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: playlistModel.accent
                                    .map((value) => Color(value))
                                    .toList()
                                    .last
                                    .withValues(alpha: 0.45),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            getIconData(playlistModel.iconCodePoint),
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      playlistModel.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    /*Text(
                        category.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 2),*/
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.glassFillStrong,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${playlistModel.items.length} tracks',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -9,
              right: -9,
              child: AnimatedScale(
                scale: widget.isEditing ? playlistModel.isFromAsset ? 0 : 1 : 0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: IgnorePointer(
                  ignoring: !widget.isEditing,
                  child: GestureDetector(
                    onTap: widget.onDelete,
                    child: Container(
                      width: 27,
                      height: 27,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.remove,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*class _CategorySection extends StatelessWidget {
  final String category;
  final List<PlaylistModel> playlists;
  final void Function(PlaylistModel) onTap;
  final void Function(PlaylistModel) onEdit;
  final void Function(PlaylistModel) onDelete;

  const _CategorySection({
    required this.category,
    required this.playlists,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            category,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        ...playlists.map(
          (p) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(p.items.length.toString()),
              ),
              title: Text(p.name),
              subtitle: Text('${p.items.length} item(s)'),
              onTap: () => onTap(p),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit(p);
                  if (value == 'delete') onDelete(p);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}*/
