import 'package:get/get.dart';
import '../modules/player/media_player_binding.dart';
import '../modules/player/media_player_screen.dart';
import '../modules/splash/splash_screen.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/home/home_screen.dart';
import '../modules/home/home_binding.dart';
import '../modules/playlist_detail/playlist_detail_screen.dart';
import '../modules/playlist_detail/playlist_detail_binding.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: Routes.splashScreen,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.homeScreen,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.playlistDetails,
      page: () => const PlaylistDetailScreen(),
      bindings:[ PlaylistDetailBinding(), MediaPlayerBinding()],
    ),
    GetPage(
      name: Routes.mediaPlayerScreen,
      page: () => const MediaPlayerScreen(),
      binding: MediaPlayerBinding(),
    ),
  ];
}
