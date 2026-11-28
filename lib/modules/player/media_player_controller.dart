import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';

class MediaPlayerController extends GetxController {
  late final Player player;

  RxBool isFromAsset = false.obs;
  RxBool isPlaying = false.obs;
  Rx<Duration> position = Duration.zero.obs;
  Rx<Duration> duration = Duration.zero.obs;

  StreamSubscription? _playingSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;

  @override
  void onInit() {
    super.onInit();

    player = Player();

    _playingSubscription = player.stream.playing.listen((value) {
      debugPrint('PLAYING: $value');
      isPlaying.value = value;
    });

    _positionSubscription = player.stream.position.listen((value) {
      debugPrint('POSITION: $value');
      position.value = value;
    });

    _durationSubscription = player.stream.duration.listen((value) {
      debugPrint('DURATION: $value');
      duration.value = value;
    });

    player.stream.error.listen((error) {
      debugPrint('PLAYER ERROR: $error');
    });

    player.stream.log.listen((log) {
      debugPrint(
        'PLAYER LOG: ${log.prefix} - ${log.text}',
      );
    });
  }

  Future<void> play(String url, bool isFromAsset) async {
    debugPrint("URL: $url");
    debugPrint("Is Assets: $isFromAsset");

    if(isFromAsset) {
      final bytes = await rootBundle.load(url);

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/tempSong.mp3');

      await file.writeAsBytes(
        bytes.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        ),
        flush: true,
      );

      await player.open(Media(file.path), play: true);
    } else {
      await player.open(Media(url), play: true);
    }
  }

  Future<void> pause() async {
    await player.pause();
  }

  Future<void> resume() async {
    await player.play();
  }

  Future<void> togglePlayPause() async {
    if (player.state.playing) {
      await pause();
    } else {
      await resume();
    }
  }

  Future<void> seek(double seconds) async {
    await player.seek(
      Duration(seconds: seconds.toInt()),
    );
  }

  Future<void> stop() async {
    await player.stop();
  }

  @override
  void onClose() {
    _playingSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();

    player.dispose();

    super.onClose();
  }
}