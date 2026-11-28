import 'package:media_kit/media_kit.dart';

Future<Duration> getMediaDuration(String path) async {
  final player = Player();

  try {
    await player.open(
      Media(path),
      play: false,
    );

    return await player.stream.duration.first;
  } finally {
    await player.dispose();
  }
}