import 'package:flutter/widgets.dart';

import '../../../core/api.dart';
import 'live_video_native.dart' if (dart.library.js_interop) 'live_video_web.dart' as impl;

enum LivePhase { idle, loading, playing, failed }

/// 1 = HD, 2 = smooth (EZVIZ quality codes).
enum StreamQuality {
  hd(1),
  smooth(2);

  const StreamQuality(this.code);
  final int code;
}

class LiveState {
  const LiveState(this.phase, [this.error]);
  final LivePhase phase;
  final Object? error;
}

/// Live view of one camera channel. EZVIZ cameras stream H.265:
/// - iOS / Android / macOS: cloud HLS (`supportH265=1`) played by mpv (media_kit).
/// - Web: EZVIZ's EZUIKit player on ezopen:// URLs (needs the player token).
abstract class LiveVideo {
  static LiveVideo create() => impl.createLiveVideo();

  final state = ValueNotifier(const LiveState(LivePhase.idle));

  Future<void> open(Api api, String serial, int channel, StreamQuality quality, {required bool muted});

  void setMuted(bool muted);

  Widget view();

  void dispose() => state.dispose();
}
