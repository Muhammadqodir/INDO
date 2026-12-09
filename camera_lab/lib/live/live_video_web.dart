import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../ezviz/ezviz_api.dart';
import '../lab_controller.dart';
import 'live_video.dart';

/// `window.indoEzviz`, defined in web/ezviz_player.js around EZUIKit.
@JS('indoEzviz')
external _EzvizJs? get _ezviz;

extension type _EzvizJs._(JSObject _) implements JSObject {
  external void create(String id, String token, String domain, String url, bool audio, JSFunction onEvent);
  external void destroy(String id);
  external void sound(String id, bool on);
}

LiveVideo createLiveVideo() => _EzuikitLiveVideo();

/// Browsers cannot play EZVIZ's H.265 HLS, so the web build uses EZVIZ's
/// EZUIKit player, which decodes ezopen:// streams with WebCodecs / WASM.
class _EzuikitLiveVideo extends LiveVideo {
  static int _seq = 0;
  final String _id = 'ezviz-player-${_seq++}';
  int _session = 0;
  Timer? _watchdog;
  Future<void> Function()? _reopen;

  @override
  String get transport => 'ezopen · EZUIKit';

  void _fail(Object e) {
    _watchdog?.cancel();
    _ezviz?.destroy(_id);
    state.value = LiveState(LivePhase.failed, e);
  }

  Future<void> _attached() async {
    for (var i = 0; i < 50; i++) {
      if (web.document.getElementById(_id) != null) return;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    throw StateError('Video element was not attached');
  }

  @override
  Future<void> open(LabController lab, String serial, int channel, StreamQuality quality, {required bool muted}) async {
    _reopen = () => open(lab, serial, channel, quality, muted: muted);
    final session = ++_session;
    _watchdog?.cancel();
    state.value = const LiveState(LivePhase.loading);
    final js = _ezviz;
    js?.destroy(_id);
    try {
      if (js == null) throw StateError('The EZVIZ web player (ezuikit.js) did not load.');
      final token = await lab.playerToken();
      await _attached();
      if (session != _session) return;
      // International accounts use the open.ezviz.com host in ezopen URLs.
      final url = 'ezopen://open.ezviz.com/$serial/$channel${quality == StreamQuality.hd ? '.hd' : ''}.live';
      js.create(
        _id,
        token.accessToken,
        token.areaDomain,
        url,
        !muted,
        ((JSString type, JSString data) => _onEvent(session, type.toDart, data.toDart)).toJS,
      );
      _watchdog = Timer(const Duration(seconds: 45), () {
        if (session == _session && state.value.phase == LivePhase.loading) {
          _fail('No video after 45 s. Check the camera is online, then retry.');
        }
      });
    } catch (e) {
      if (session == _session) _fail(e);
    }
  }

  void _onEvent(int session, String type, String data) {
    if (session != _session) return;
    switch (type) {
      case 'firstFrame' || 'videoInfo' || 'success':
        if (state.value.phase == LivePhase.loading) {
          _watchdog?.cancel();
          state.value = const LiveState(LivePhase.playing);
        }
      case 'error':
        _fail('EZVIZ player: ${_describe(data)}');
    }
  }

  static String _describe(String data) {
    try {
      final e = jsonDecode(data) as Map<String, dynamic>;
      final msg = e['msg'] ?? e['message'] ?? e['data']?['msg'];
      final code = e['retcode'] ?? e['code'];
      return [
        if (msg != null) '$msg',
        if (code != null) '($code)',
        if (msg == null && e['stage'] != null) 'failed at ${e['stage']}',
      ].join(' ');
    } catch (_) {
      return data;
    }
  }

  @override
  void setMuted(bool muted) => _ezviz?.sound(_id, !muted);

  @override
  Widget view() => HtmlElementView.fromTagName(
    tagName: 'div',
    onElementCreated: (element) {
      final div = element as web.HTMLDivElement
        ..id = _id
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.background = '#000';
      div.setAttribute('data-ezviz', '');
      // A new element (e.g. after a layout change) needs a new player.
      if (state.value.phase != LivePhase.idle) _reopen?.call();
    },
  );

  @override
  void dispose() {
    _session++;
    _watchdog?.cancel();
    _ezviz?.destroy(_id);
    super.dispose();
  }
}
