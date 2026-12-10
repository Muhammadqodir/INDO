import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/api.dart';
import 'live_video.dart';

LiveVideo createLiveVideo() => _MpvLiveVideo();

/// EZVIZ serves H.265 in MPEG-TS over HLS, which AVPlayer cannot decode;
/// mpv (FFmpeg) plays it on every native platform.
class _MpvLiveVideo extends LiveVideo {
  _MpvLiveVideo() {
    _subs
      ..add(
        _player.stream.width.listen((w) {
          if (w != null && w > 0 && state.value.phase == LivePhase.loading) {
            _watchdog?.cancel();
            state.value = const LiveState(LivePhase.playing);
          }
        }),
      )
      ..add(
        _player.stream.error.listen((e) {
          if (state.value.phase == LivePhase.loading) _fail(e);
        }),
      );
  }

  final _player = Player();
  late final _video = VideoController(_player);
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _watchdog;
  int _session = 0;

  void _fail(Object e) {
    _watchdog?.cancel();
    state.value = LiveState(LivePhase.failed, e);
    _player.stop();
  }

  @override
  Future<void> open(Api api, String serial, int channel, StreamQuality quality, {required bool muted}) async {
    final session = ++_session;
    _watchdog?.cancel();
    state.value = const LiveState(LivePhase.loading);
    await _player.stop();
    try {
      final json = await api.get('/cameras/$serial/live', {'channel': channel, 'quality': quality.code, 'protocol': 2});
      final url = (json as Map)['url'] as String?;
      if (url == null) throw ApiException('No stream URL');
      if (session != _session) return;
      await _player.setVolume(muted ? 0 : 100);
      await _player.open(Media(url));
      // The cloud needs a few seconds to start pulling the camera.
      _watchdog = Timer(const Duration(seconds: 45), () {
        if (session == _session && state.value.phase == LivePhase.loading) _fail(TimeoutException('No video after 45 s'));
      });
    } catch (e) {
      if (session == _session) _fail(e);
    }
  }

  @override
  void setMuted(bool muted) => _player.setVolume(muted ? 0 : 100);

  @override
  Widget view() => Video(controller: _video, controls: NoVideoControls, fill: Colors.black);

  @override
  void dispose() {
    _session++;
    _watchdog?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
