import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/media.dart';
import '../../ui/widgets.dart';
import 'live/live_video.dart';

/// Live video of one camera with overlay controls. On the web, when the
/// server does not share the EZVIZ player token with clients, it shows a
/// fresh snapshot every 15 seconds instead.
class LivePanel extends ConsumerStatefulWidget {
  const LivePanel({
    super.key,
    required this.serial,
    required this.name,
    this.channel = 1,
    this.online,
    this.snapshotUrl,
    this.statusChangedAt,
    this.onFullscreen,
    this.fullscreen = false,
  });

  final String serial;
  final String name;
  final int channel;
  final bool? online;
  final String? snapshotUrl;
  final DateTime? statusChangedAt;
  final VoidCallback? onFullscreen;
  final bool fullscreen;

  @override
  ConsumerState<LivePanel> createState() => _LivePanelState();
}

class _LivePanelState extends ConsumerState<LivePanel> {
  LiveVideo? _video;
  StreamQuality _quality = StreamQuality.smooth;
  bool _muted = true;
  bool _snapshotMode = false;
  String? _snapUrl;
  Timer? _snapTimer;
  bool _capturing = false;

  Api get _api => ref.read(apiProvider);

  @override
  void initState() {
    super.initState();
    _snapUrl = widget.snapshotUrl;
    if (widget.online != false) _start();
  }

  @override
  void didUpdateWidget(LivePanel old) {
    super.didUpdateWidget(old);
    if (old.serial != widget.serial) {
      _stop();
      _snapUrl = widget.snapshotUrl;
      _snapshotMode = false;
      if (widget.online != false) _start();
    }
  }

  void _start() {
    final v = _video ??= LiveVideo.create()..state.addListener(_onState);
    v.open(_api, widget.serial, widget.channel, _quality, muted: _muted);
  }

  void _onState() {
    final s = _video?.state.value;
    // Web clients without the shared player token: fall back to snapshots.
    if (kIsWeb && s?.phase == LivePhase.failed && s?.error is ApiException && (s!.error as ApiException).status == 403) {
      _stop();
      setState(() => _snapshotMode = true);
      _refreshSnapshot();
      _snapTimer = Timer.periodic(const Duration(seconds: 15), (_) => _refreshSnapshot());
      return;
    }
    if (mounted) setState(() {});
  }

  Future<void> _refreshSnapshot() async {
    try {
      final json = await _api.post('/cameras/${widget.serial}/capture', {'channel': widget.channel});
      final url = (json as Map)['url'] as String?;
      if (mounted && url != null) setState(() => _snapUrl = url);
    } catch (_) {}
  }

  void _stop() {
    _snapTimer?.cancel();
    _video?.state.removeListener(_onState);
    _video?.dispose();
    _video = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Future<void> _capture() async {
    setState(() => _capturing = true);
    try {
      final json = await _api.post('/cameras/${widget.serial}/capture', {'channel': widget.channel});
      final url = (json as Map)['url'] as String?;
      if (!mounted || url == null) return;
      toast(context, context.l.snapshotSaved);
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: GestureDetector(
            onTap: () => Navigator.pop(ctx),
            child: AspectRatio(aspectRatio: 16 / 9, child: NetImage(url)),
          ),
        ),
      );
    } catch (e) {
      if (mounted) toast(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final phase = _video?.state.value.phase ?? LivePhase.idle;
    final offline = widget.online == false;
    final radius = widget.fullscreen ? BorderRadius.zero : BorderRadius.circular(16);

    Widget body;
    if (offline) {
      body = Stack(
        fit: StackFit.expand,
        children: [
          if (_snapUrl != null) Opacity(opacity: 0.35, child: NetImage(_snapUrl)),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.videoOff, color: Colors.white, size: 32),
                  const SizedBox(height: 10),
                  Text(
                    l.offlineTitle(widget.name),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  if (widget.statusChangedAt != null)
                    Text(
                      l.offlineHint(context.dateTime(widget.statusChangedAt)),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    } else if (_snapshotMode) {
      body = _snapUrl == null ? const Center(child: CircularProgressIndicator(color: Colors.white)) : NetImage(_snapUrl, fit: BoxFit.contain);
    } else {
      body = Stack(
        fit: StackFit.expand,
        children: [
          if (_video != null) _video!.view(),
          if (phase == LivePhase.loading) ...[
            if (_snapUrl != null) Opacity(opacity: 0.5, child: NetImage(_snapUrl)),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  const SizedBox(height: 10),
                  Text(l.connecting, style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
          if (phase == LivePhase.failed)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.cloudAlert, color: Colors.white, size: 30),
                  const SizedBox(height: 8),
                  Text(
                    l.videoFailed,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(width: 160, child: AppButton(l.retry, height: 40, onPressed: _start)),
                ],
              ),
            ),
        ],
      );
    }

    final panel = ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            body,
            Positioned(
              top: 10,
              left: 10,
              child: offline
                  ? Pill(l.offline, dot: C.muted2)
                  : (phase == LivePhase.playing || _snapshotMode)
                  ? Pill(_snapshotMode ? context.timeOrDate(DateTime.now()) : l.live, tone: Tone.red, dot: Colors.white)
                  : const SizedBox(),
            ),
            if (!offline)
              Positioned(
                right: 8,
                bottom: 8,
                left: 8,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 6)]),
                      ),
                    ),
                    const Spacer(),
                    if (!_snapshotMode) ...[
                      _OverlayButton(
                        label: _quality == StreamQuality.hd ? 'HD' : 'SD',
                        tooltip: l.quality,
                        onTap: () {
                          setState(() => _quality = _quality == StreamQuality.hd ? StreamQuality.smooth : StreamQuality.hd);
                          _start();
                        },
                      ),
                      _OverlayButton(
                        icon: _muted ? LucideIcons.volumeX : LucideIcons.volume2,
                        onTap: () {
                          setState(() => _muted = !_muted);
                          _video?.setMuted(_muted);
                        },
                      ),
                    ],
                    _OverlayButton(icon: LucideIcons.camera, tooltip: l.takePhoto, busy: _capturing, onTap: _capture),
                    if (widget.onFullscreen != null)
                      _OverlayButton(
                        icon: widget.fullscreen ? LucideIcons.minimize2 : LucideIcons.maximize2,
                        tooltip: l.fullscreen,
                        onTap: widget.onFullscreen!,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    if (widget.fullscreen) return panel;
    return AspectRatio(aspectRatio: 16 / 9, child: panel);
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({this.icon, this.label, required this.onTap, this.tooltip, this.busy = false});
  final IconData? icon;
  final String? label;
  final VoidCallback onTap;
  final String? tooltip;
  final bool busy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: Semantics(
      button: true,
      label: tooltip ?? label,
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: Container(
          height: 36,
          constraints: const BoxConstraints(minWidth: 36),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: const Color(0x73000000), borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : label != null
              ? Text(
                  label!,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                )
              : Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    ),
  );
}
