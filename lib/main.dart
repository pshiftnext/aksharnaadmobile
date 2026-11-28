import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:media_kit/media_kit.dart';

import 'app.dart';
import 'data/services/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only. A sadhu holding this one-handed during aarti does not want
  // the layout flipping. Video goes fullscreen landscape on its own screen.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);


  // Ensure the Media Kit should be initialized before using it.
  MediaKit.ensureInitialized();

  // Offline local database for playlists & media metadata.
  await HiveService.init();

  // Enables background playback + lock-screen / notification transport
  // controls for audio (play, pause, next, previous).
  await JustAudioBackground.init(
    androidNotificationChannelId: 'vraj.app.akshar_naad.audio',
    androidNotificationChannelName: 'BAPS Naad',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: true,
  );

  runApp(const AksharNaad());
}