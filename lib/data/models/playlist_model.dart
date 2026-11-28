import 'package:hive/hive.dart';

import 'media_item_model.dart';

/// Represents a category-wise playlist containing audio/video items.
class PlaylistModel extends HiveObject {
  String id;
  String name;
  String hindiName;
  String gujaratiName;
  List<MediaItemModel> items;
  int createdAt;
  int iconCodePoint;
  List<int> accent;
  bool isFromAsset = false;

  PlaylistModel(
      {required this.id,
      required this.name,
      required this.hindiName,
      required this.gujaratiName,
      List<MediaItemModel>? items,
      int? createdAt,
      required this.iconCodePoint,
      required this.accent,
      isAsset})
      : items = items ?? [],
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        isFromAsset = isAsset;
}

/// Manual Hive adapter (no code-gen / build_runner required).
class PlaylistModelAdapter extends TypeAdapter<PlaylistModel> {
  @override
  final int typeId = 0;

  @override
  PlaylistModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlaylistModel(
      id: fields[0] as String,
      name: fields[1] as String,
      hindiName: fields[2] as String,
      gujaratiName: fields[3] as String,
      items: fields[4] is List ? fields[4].cast<MediaItemModel>() : [],
      createdAt: fields[5] as int?,
      iconCodePoint: fields[6] as int,
      accent: (fields[7] as List).cast<int>(),
      isAsset: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PlaylistModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.hindiName)
      ..writeByte(3)
      ..write(obj.gujaratiName)
      ..writeByte(4)
      ..write(obj.items)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.iconCodePoint)
      ..writeByte(7)
      ..write(obj.accent)
      ..writeByte(8)
      ..write(obj.isFromAsset);
  }
}
