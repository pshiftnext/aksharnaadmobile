import 'package:get/get.dart';

import '../../data/models/media_item_model.dart';
import '../../data/models/playlist_model.dart';
import '../../data/services/media_picker_service.dart';
import '../../routes/app_routes.dart';

class PlaylistDetailController extends GetxController {
  late final PlaylistModel playlist;
  final mediaItems = <MediaItemModel>[].obs;
  final isImporting = false.obs;
  RxBool isPlaying = true.obs;
  RxDouble progress = 0.0.obs;
  Rx<MediaItemModel> currentMediaItemModel = MediaItemModel(
    id: "",
    title: "",
    hindiTitle: "",
    gujaratiTitle: "",
    filePath: "",
    type: "",
    accent: [],
    duration: 0
  ).obs;

  @override
  void onInit() {
    super.onInit();
    playlist = Get.arguments as PlaylistModel;
    mediaItems.value = playlist.items;
  }

  Future<void> addAudio() async {
    try {
      isImporting.value = true;
      final picked = await MediaPickerService.pickAudioFiles();
      if (picked.isEmpty) return;
      playlist.items.addAll(picked);
      await playlist.save();
      mediaItems.value = playlist.items;
      mediaItems.refresh();
    } finally {
      isImporting.value = false;
    }
  }

  Future<void> addVideo() async {
    try {
      isImporting.value = true;
      final picked = await MediaPickerService.pickVideoFiles();
      if (picked.isEmpty) return;
      playlist.items.addAll(picked);
      await playlist.save();
      mediaItems.value = playlist.items;
      mediaItems.refresh();
    } finally {
      isImporting.value = false;
    }
  }

  Future<void> removeItem(MediaItemModel item) async {
    playlist.items.removeWhere((e) => e.id == item.id);
    await playlist.save();
    mediaItems.value = playlist.items;
    mediaItems.refresh();
  }

  Future<void> renameItem(MediaItemModel item, String newTitle) async {
    if (newTitle.trim().isEmpty) return;
    item.title = newTitle.trim();
    await playlist.save();
    mediaItems.refresh();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = playlist.items.removeAt(oldIndex);
    playlist.items.insert(newIndex, item);
    playlist.save();
    mediaItems.value = playlist.items;
    mediaItems.refresh();
  }
}
