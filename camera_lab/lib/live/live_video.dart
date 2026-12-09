import 'package:flutter/widgets.dart';

import '../ezviz/ezviz_api.dart';
import '../lab_controller.dart';
import 'live_video_native.dart' if (dart.library.js_interop) 'live_video_web.dart' as impl;

enum LivePhase { idle, loading, playing, failed }

class LiveState {
  const LiveState(this.phase, [this.error]);
  final LivePhase phase;
  final Object? error;
}

/// Live view of one camera channel. EZVIZ cameras stream H.265, so each
/// platform needs a decoder that handles it:
/// - iOS / Android / macOS: cloud HLS (`supportH265=1`) played by mpv (media_kit).
/// - Web: EZVIZ's own EZUIKit player (WebAssembly / WebCodecs) on ezopen:// URLs.
abstract class LiveVideo {
  static LiveVideo create() => impl.createLiveVideo();

  final state = ValueNotifier(const LiveState(LivePhase.idle));

  /// Short label for the info table, e.g. "HLS · mpv".
  String get transport;

  Future<void> open(LabController lab, String serial, int channel, StreamQuality quality, {required bool muted});

  void setMuted(bool muted);

  Widget view();

  void dispose() => state.dispose();
}
