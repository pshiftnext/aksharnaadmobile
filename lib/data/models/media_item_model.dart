import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';

/// Represents a single audio or video file added from the device storage.
class MediaItemModel extends HiveObject {
  String id;
  String title;
  String hindiTitle;
  String gujaratiTitle;
  String filePath;
  String type; // 'audio' or 'video'
  String? thumbnailPath;
  int dateAdded;
  List<int> accent;
  final int  duration;
  //List<Color>? accent = const [Color(0xFFB3441D), Color(0xFFF4A340)];

  MediaItemModel({
    required this.id,
    required this.title,
    required this.hindiTitle,
    required this.gujaratiTitle,
    required this.filePath,
    required this.type,
    this.thumbnailPath,
    int? dateAdded,
    required this.accent,
    this.duration = 0,
  }) : dateAdded = dateAdded ?? DateTime.now().millisecondsSinceEpoch;

  bool get isAudio => type == 'audio';
  bool get isVideo => type == 'video';
  Duration get durationValue => Duration(milliseconds: duration);
}

/// Manual Hive adapter (no code-gen / build_runner required).
class MediaItemModelAdapter extends TypeAdapter<MediaItemModel> {
  @override
  final int typeId = 1;

  @override
  MediaItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MediaItemModel(
      id: fields[0] as String,
      title: fields[1] as String,
      hindiTitle: fields[2] as String,
      gujaratiTitle: fields[3] as String,
      filePath: fields[4] as String,
      type: fields[5] as String,
      thumbnailPath: fields[6] as String?,
      dateAdded: fields[7] as int?,
      accent:  (fields[8] as List).cast<int>(),
      //accent: fields[8] as List<Color>? ?? const [Color(0xFFB3441D), Color(0xFFF4A340)],
      duration: fields[9] as int
    );
  }

  @override
  void write(BinaryWriter writer, MediaItemModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.hindiTitle)
      ..writeByte(3)
      ..write(obj.gujaratiTitle)
      ..writeByte(4)
      ..write(obj.filePath)
      ..writeByte(5)
      ..write(obj.type)
      ..writeByte(6)
      ..write(obj.thumbnailPath)
      ..writeByte(7)
      ..write(obj.dateAdded)
      ..writeByte(8)
      ..write(obj.accent)
      ..writeByte(9)
      ..write(obj.duration);// ?? const [Color(0xFFB3441D), Color(0xFFF4A340)]);
  }
}
