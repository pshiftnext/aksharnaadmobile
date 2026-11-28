import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/helpers.dart';
import '../../data/models/media_item_model.dart';
import '../../data/models/playlist_model.dart';
import '../../data/services/hive_service.dart';
import '../../data/services/media_picker_service.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  static const _uuid = Uuid();

  final playlists = <PlaylistModel>[].obs;

  final RxBool isEditing = false.obs;

  void enterEditMode() {
    isEditing.value = true;
  }

  void exitEditMode() {
    isEditing.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    MediaPickerService.requestPermissions();
    loadPlaylists();
  }

  void loadPlaylists() async {
    final playlistModelsData = HiveService.playlistBox.values.toList();
    if (playlistModelsData.isNotEmpty) {
      playlists.value = HiveService.playlistBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      await createInbuiltPlaylistModels();
    }
  }

  Future<void> createPlaylist({
    required String name,
    required String hindiName,
    required String gujaratiName,
    required IconData icon,
    required List<int> accent,
  }) async {
    final playlist = PlaylistModel(
      id: _uuid.v4(),
      name: name.trim(),
      hindiName: hindiName.trim(),
      gujaratiName: gujaratiName.trim(),
      iconCodePoint: icon.codePoint,
      accent: accent,
    );
    await HiveService.playlistBox.put(playlist.id, playlist);
    loadPlaylists();
  }

  Future<void> renamePlaylist(
    PlaylistModel playlist, {
    required String newName,
    required String newHindiName,
    required String newGujaratiName,
    required IconData newIcon,
    required List<int> newAccent,
  }) async {
    playlist.name = newName.trim();
    playlist.hindiName = newHindiName.trim();
    playlist.gujaratiName = newGujaratiName.trim();
    playlist.iconCodePoint = newIcon.codePoint;
    playlist.accent = newAccent;
    await playlist.save();
    loadPlaylists();
  }

  Future<void> deletePlaylist(PlaylistModel playlist) async {
    Get.defaultDialog(
      title: 'Delete Naad List',
      middleText: 'Delete "${playlist.name}"? This cannot be undone.',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () async {
        await playlist.delete();
        exitEditMode();
        loadPlaylists();
        Get.back();
      },
    );
  }

  void openPlaylist(PlaylistModel playlist) async {
    final result =
        await Get.toNamed(Routes.playlistDetails, arguments: playlist);
    if (result != null) {
      loadPlaylists();
    }
  }

  Future<void> createInbuiltPlaylistModels() async {
    await HiveService.playlistBox.put(
        _uuid.v4(),
        PlaylistModel(
            id: _uuid.v4(),
            name: "Bhajan",
            hindiName: "भजन",
            gujaratiName: "ભજન",
            iconCodePoint: Icons.music_note_rounded.codePoint,
            accent: const [Color(0xFF6C3EA6), Color(0xFFE895D0)]
                .map((e) => e.value)
                .toList(),
            isAsset: false));

    await HiveService.playlistBox.put(
        _uuid.v4(),
        PlaylistModel(
            id: _uuid.v4(),
            name: "Chesta",
            hindiName: "चेष्टा",
            gujaratiName: "ચેસ્ટા",
            iconCodePoint: Icons.self_improvement_rounded.codePoint,
            accent: const [Color(0xFF1F5C6B), Color(0xFF37D2C0)]
                .map((e) => e.value)
                .toList(),
            isAsset: false));

    await HiveService.playlistBox.put(
        _uuid.v4(),
        PlaylistModel(
            id: _uuid.v4(),
            name: "Katha",
            hindiName: "कहानी",
            gujaratiName: "કથા",
            iconCodePoint: Icons.menu_book_rounded.codePoint,
            accent: const [Color(0xFF3A2E82), Color(0xFF8B7BE8)]
                .map((e) => e.value)
                .toList(),
            isAsset: false));

    await HiveService.playlistBox.put(
        _uuid.v4(),
        PlaylistModel(
            id: _uuid.v4(),
            name: "BAPS",
            hindiName: "BAPS",
            gujaratiName: "BAPS",
            iconCodePoint: Icons.local_fire_department_rounded.codePoint,
            items: [
              MediaItemModel(
                  id: _uuid.v4(),
                  title: "Dhun",
                  hindiTitle: "Dhun",
                  gujaratiTitle: "Dhun",
                  filePath: "assets/audio/dhun.mp3",
                  type: "audio",
                  accent:
                  allColorAccents[Random().nextInt(allColorAccents.length)]
                      .map((e) => e.value)
                      .toList(),
                  duration: Duration(minutes: 01, seconds: 02).inMilliseconds
              ),
              MediaItemModel(
                  id: _uuid.v4(),
                  title: "Chesta",
                  hindiTitle: "चेष्टा",
                  gujaratiTitle: "ચેસ્ટા",
                  filePath: "assets/audio/cheshta.mp3",
                  type: "audio",
                  accent:
                  allColorAccents[Random().nextInt(allColorAccents.length)]
                      .map((e) => e.value)
                      .toList(),
                  duration: Duration(minutes: 27, seconds: 05).inMilliseconds
              ),
              MediaItemModel(
                  id: _uuid.v4(),
                  title: "Aarti",
                  hindiTitle: "Aarti",
                  gujaratiTitle: "Aarti",
                  filePath: "assets/audio/arti.mp3",
                  type: "audio",
                  accent:
                  allColorAccents[Random().nextInt(allColorAccents.length)]
                      .map((e) => e.value)
                      .toList(),
                  duration: Duration(minutes: 03, seconds: 38).inMilliseconds
              ),
              MediaItemModel(
                  id: _uuid.v4(),
                  title: "Thal",
                  hindiTitle: "Thal",
                  gujaratiTitle: "Thal",
                  filePath: "assets/audio/thaal.mp3",
                  type: "audio",
                  accent:
                  allColorAccents[Random().nextInt(allColorAccents.length)]
                      .map((e) => e.value)
                      .toList(),
                  duration: Duration(minutes: 04, seconds: 50).inMilliseconds
              ),
            ],
            accent: const [Color(0xFFB3441D), Color(0xFFF4A340)]
                .map((e) => e.value)
                .toList(),
            isAsset: true));

    loadPlaylists();
  }
}
