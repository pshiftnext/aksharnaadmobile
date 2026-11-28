import 'dart:math';

import 'package:akshar_naad/core/utils/helpers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/validators.dart';
import '../models/media_item_model.dart';

class MediaPickerService {
  static const _uuid = Uuid();

  /// Requests the correct storage/media permission depending on platform version.
  static Future<bool> requestPermissions() async {
    final audioStatus = await Permission.audio.request();
    final videoStatus = await Permission.videos.request();
    final storageStatus = await Permission.storage.request();

    return audioStatus.isGranted ||
        videoStatus.isGranted ||
        storageStatus.isGranted;
  }

  /// Lets the user pick one or more audio files from local device storage.
  static Future<List<MediaItemModel>> pickAudioFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );
    if (result == null) return [];

    final mediaItems = await Future.wait(
      result.files
          .where((f) => f.path != null)
          .map(
            (f) async {
              final duration = await getMediaDuration(f.path!);
              return MediaItemModel(
                id: _uuid.v4(),
                title: f.name,
                hindiTitle: f.name,
                gujaratiTitle: f.name,
                filePath: f.path!,
                type: 'audio',
                accent: allColorAccents[Random().nextInt(
                    allColorAccents.length)]
                    .map((e) => e.value)
                    .toList(),
                duration: duration.inMilliseconds,
              );
            }
          ),
    );

    return mediaItems;
  }

  /// Lets the user pick one or more video files from local device storage.
  static Future<List<MediaItemModel>> pickVideoFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.video,
      allowMultiple: true,
    );
    if (result == null) return [];

    final mediaItems = await Future.wait(
        result.files
        .where((f) => f.path != null)
        .map(
          (f) async {
            final duration = await getMediaDuration(f.path!);
            return MediaItemModel(
              id: _uuid.v4(),
              title: f.name,
              hindiTitle: f.name,
              gujaratiTitle: f.name,
              filePath: f.path!,
              type: 'video',
              accent: allColorAccents[Random().nextInt(allColorAccents.length)]
                  .map((e) => e.value)
                  .toList(),
              duration: duration.inMilliseconds,
            );
          }
        ),
    );
    return mediaItems;
  }
}
