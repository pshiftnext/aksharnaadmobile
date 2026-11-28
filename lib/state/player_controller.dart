import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_audio_background/just_audio_background.dart';


enum RepeatMode { off, one, all }

/// Playback state for the whole app.
///
/// The clock here is simulated so the project runs and is fully navigable with
/// zero plugins and no media files. Everything the UI touches is already the
/// right shape for a real engine — swap the body of [play], [pause], [seek]
/// and [_tick] for `just_audio` + `audio_service` (audio) and `video_player`
/// (katha, sabha) and no widget needs to change.
///
/// See README for the exact swap.
class PlayerController extends ChangeNotifier {
  MediaItem? _current;
  List<MediaItem> _queue = const [];
  int _index = -1;

  bool _playing = false;
  Duration _position = Duration.zero;
  double _speed = 1.0;
  RepeatMode _repeat = RepeatMode.off;

  Timer? _clock;

  MediaItem? get current => _current;
  List<MediaItem> get queue => _queue;
  bool get playing => _playing;
  Duration get position => _position;
  Duration get duration => _current?.duration ?? Duration.zero;
  double get speed => _speed;
  RepeatMode get repeat => _repeat;
  bool get hasNext => _index >= 0 && _index < _queue.length - 1;
  bool get hasPrevious => _index > 0;

  double get progress {
    final total = duration.inMilliseconds;
    if (total <= 0) return 0;
    return (_position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  /// Start [item], using [queue] for next/previous. Pass the visible list so
  /// skipping follows what the sadhu is actually looking at.
  void playItem(MediaItem item, {List<MediaItem>? queue}) {
    _queue = queue ?? [item];
    _index = _queue.indexOf(item);
    if (_index < 0) {
      _queue = [item, ..._queue];
      _index = 0;
    }
    _current = item;
    _position = Duration.zero;
    _playing = true;
    _startClock();
    notifyListeners();
  }

  void togglePlayPause() => _playing ? pause() : play();

  void play() {
    if (_current == null) return;
    _playing = true;
    _startClock();
    notifyListeners();
  }

  void pause() {
    _playing = false;
    _clock?.cancel();
    notifyListeners();
  }

  void stop() {
    _clock?.cancel();
    _playing = false;
    _current = null;
    _queue = const [];
    _index = -1;
    _position = Duration.zero;
    notifyListeners();
  }

  void seek(Duration to) {
    _position = Duration(
      milliseconds: to.inMilliseconds.clamp(0, duration.inMilliseconds),
    );
    notifyListeners();
  }

  void skipBy(Duration delta) => seek(_position + delta);

  void next() {
    if (!hasNext) {
      if (_repeat == RepeatMode.all && _queue.isNotEmpty) {
        _index = -1;
      } else {
        return;
      }
    }
    _index++;
    _current = _queue[_index];
    _position = Duration.zero;
    if (_playing) _startClock();
    notifyListeners();
  }

  /// Standard media behaviour: restart the track unless already near the top.
  void previous() {
    if (_position > const Duration(seconds: 3) || !hasPrevious) {
      seek(Duration.zero);
      return;
    }
    _index--;
    _current = _queue[_index];
    _position = Duration.zero;
    if (_playing) _startClock();
    notifyListeners();
  }

  /// Katha runs to an hour. Faster playback is the single most requested
  /// feature in every long-form devotional app.
  void setSpeed(double value) {
    _speed = value.clamp(0.5, 2.0);
    notifyListeners();
  }

  void cycleRepeat() {
    _repeat = RepeatMode.values[(_repeat.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  void _startClock() {
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    if (!_playing || _current == null) return;
    _position += Duration(milliseconds: (250 * _speed).round());
    if (_position >= duration) {
      if (_repeat == RepeatMode.one) {
        _position = Duration.zero;
      } else if (hasNext || _repeat == RepeatMode.all) {
        next();
        return;
      } else {
        _position = duration;
        pause();
        return;
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }
}

/// Plain InheritedNotifier so the project has no state-management dependency.
/// Drop in Riverpod, Bloc or Provider later if you prefer — only this file and
/// the `PlayerScope.of(context)` call sites change.
class PlayerScope extends InheritedNotifier<PlayerController> {
  const PlayerScope({
    super.key,
    required PlayerController controller,
    required super.child,
  }) : super(notifier: controller);

  static PlayerController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlayerScope>();
    assert(scope != null, 'No PlayerScope above this widget');
    return scope!.notifier!;
  }

  /// Use when you need the controller but don't want to rebuild on every tick.
  static PlayerController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<PlayerScope>();
    assert(scope != null, 'No PlayerScope above this widget');
    return scope!.notifier!;
  }
}
