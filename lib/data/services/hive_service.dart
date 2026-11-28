import 'package:hive_flutter/hive_flutter.dart';
import '../models/playlist_model.dart';
import '../models/media_item_model.dart';

class HiveService {
  static const String playlistBoxName = 'playlists';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PlaylistModelAdapter());
    Hive.registerAdapter(MediaItemModelAdapter());
    await Hive.openBox<PlaylistModel>(playlistBoxName);
  }

  static Box<PlaylistModel> get playlistBox =>
      Hive.box<PlaylistModel>(playlistBoxName);
}
