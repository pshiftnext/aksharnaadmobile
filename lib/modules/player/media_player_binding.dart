import 'package:get/get.dart';

import 'media_player_controller.dart';

class MediaPlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MediaPlayerController>(() => MediaPlayerController());
  }
}
