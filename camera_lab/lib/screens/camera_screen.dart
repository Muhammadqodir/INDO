import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ezviz/ezviz_api.dart';
import '../lab_controller.dart';
import '../live/live_video.dart';
import '../main.dart';
import 'cameras_screen.dart' show UpperCaseFormatter;

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.lab, required this.device});
  final LabController lab;
  final EzvizDevice device;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  LabController get lab => widget.lab;
  String get serial => widget.device.serial;

  late EzvizDevice _device = widget.device;
  List<EzvizChannel> _channels = [
    EzvizChannel({'channelNo': 1}),
  ];
  int _channel = 1;
  StreamQuality _quality = StreamQuality.smooth;

  final LiveVideo _live = LiveVideo.create();
  bool _muted = true;
  int _ptzSpeed = 1;
  PtzDirection? _moving;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _live.dispose();
    if (_moving != null) lab.ptzStop(serial, _channel).ignore();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final results = await Future.wait([lab.deviceInfo(serial), lab.channels(serial)]);
      if (!mounted) return;
      setState(() {
        _device = results[0] as EzvizDevice;
        _channels = results[1] as List<EzvizChannel>;
        _channel = _channels.first.no;
      });
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
    _play();
  }

  Future<void> _play() => _live.open(lab, serial, _channel, _quality, muted: _muted);

  Future<void> _copyLink(StreamProtocol protocol) async {
    try {
      final live = await lab.liveUrl(serial, _channel, protocol: protocol, quality: _quality);
      await Clipboard.setData(ClipboardData(text: live.url));
      if (mounted) showMessage(context, '${protocol.label} link copied — valid for 1 hour.');
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
  }

  Future<void> _snapshot() async {
    try {
      final url = await lab.capture(serial, _channel);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (c) => Dialog(
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(url, fit: BoxFit.contain, webHtmlElementStrategy: WebHtmlElementStrategy.prefer),
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: url));
                  Navigator.pop(c);
                },
                child: const Text('Copy image link'),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
  }

  Future<void> _ptz(PtzDirection? d) async {
    final previous = _moving;
    setState(() => _moving = d);
    try {
      if (d == null) {
        if (previous != null) await lab.ptzStop(serial, _channel, previous);
      } else {
        HapticFeedback.selectionClick();
        await lab.ptzStart(serial, _channel, d, speed: _ptzSpeed);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _moving = null);
        showMessage(context, e, error: true);
      }
    }
  }

  Future<String?> _ask(String title, {String initial = '', String? label, bool code = false}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          inputFormatters: code ? [UpperCaseFormatter(), LengthLimitingTextInputFormatter(6)] : null,
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save')),
        ],
      ),
    );
  }

  Future<bool> _ensureCode() async {
    if (lab.codeFor(serial) != null) return true;
    final code = await _ask('Verification code', label: '6 letters from the camera label', code: true);
    if (code == null || code.length != 6) return false;
    await lab.saveCode(serial, code);
    return true;
  }

  Future<void> _menu(String action) async {
    try {
      switch (action) {
        case 'rename':
          final name = await _ask('Rename camera', initial: _device.name, label: 'Name');
          if (name == null || name.isEmpty) return;
          await lab.rename(serial, name);
          setState(() => _device = EzvizDevice({..._device.raw, 'deviceName': name}));
        case 'code':
          final code = await _ask(
            'Verification code',
            initial: lab.codeFor(serial) ?? '',
            label: '6 letters from the camera label',
            code: true,
          );
          if (code == null || code.length != 6) return;
          await lab.saveCode(serial, code);
          _play();
        case 'encrypt-off' || 'encrypt-on':
          if (!await _ensureCode()) return;
          final on = action == 'encrypt-on';
          await lab.setEncryption(serial, on: on);
          setState(() => _device = EzvizDevice({..._device.raw, 'isEncrypt': on ? 1 : 0}));
          if (mounted) showMessage(context, on ? 'Video encryption on' : 'Video encryption off');
          _play();
        case 'delete':
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Remove camera?'),
              content: Text(
                '${_device.name} ($serial) will be removed from this EZVIZ account. '
                'You can add it again with its verification code.',
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  style: TextButton.styleFrom(foregroundColor: Palette.danger),
                  child: const Text('Remove'),
                ),
              ],
            ),
          );
          if (ok != true) return;
          await lab.deleteDevice(serial);
          if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final video = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _videoBox(),
        const SizedBox(height: 12),
        _streamControls(),
        if (_device.encrypted == true) ...[const SizedBox(height: 12), _encryptionBanner()],
      ],
    );
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_channels.length > 1) ...[_section('Lens'), _channelPicker(), const SizedBox(height: 20)],
        _section('Pan / tilt'),
        _ptzPad(),
        const SizedBox(height: 20),
        _section('Device'),
        _info(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_device.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          PopupMenuButton<String>(
            onSelected: _menu,
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'rename', child: Text('Rename')),
              const PopupMenuItem(value: 'code', child: Text('Verification code…')),
              _device.encrypted == false
                  ? const PopupMenuItem(value: 'encrypt-on', child: Text('Turn video encryption on'))
                  : const PopupMenuItem(value: 'encrypt-off', child: Text('Turn video encryption off')),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Remove from account', style: TextStyle(color: Palette.danger)),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: wide
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: video),
                    const SizedBox(width: 24),
                    SizedBox(width: 340, child: side),
                  ],
                ),
              )
            : Constrained(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [video, const SizedBox(height: 20), side],
                ),
              ),
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title.toUpperCase(),
      style: const TextStyle(fontSize: 12, letterSpacing: .8, fontWeight: FontWeight.w600, color: Palette.mutedText),
    ),
  );

  Widget _videoBox() =>
      ValueListenableBuilder<LiveState>(valueListenable: _live.state, builder: (context, live, _) => _videoFrame(live));

  Widget _videoFrame(LiveState live) {
    final player = live.phase == LivePhase.playing;
    final e = live.error;
    final needsCode = e is EzvizException && e.code == '60019';
    // The view stays mounted in every state: on web it is a DOM element that
    // hosts the EZVIZ player, and remounting it would restart the stream.
    final content = Stack(
      fit: StackFit.expand,
      children: [
        _live.view(),
        if (live.phase == LivePhase.loading)
          const IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 12),
                  Text('Starting stream — can take up to 30 s', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
          ),
        if (live.phase == LivePhase.failed)
          ColoredBox(
            color: Colors.black,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.videocam_off_outlined, color: Colors.white70, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      e is EzvizException ? '$e' : 'Stream failed to play.\n$e',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                      ),
                      onPressed: needsCode ? () => _menu('code') : _play,
                      child: Text(needsCode ? 'Enter verification code' : 'Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              content,
              if (player)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Palette.signal, borderRadius: BorderRadius.circular(4)),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              if (player)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: IconButton(
                    color: Colors.white,
                    tooltip: _muted ? 'Unmute' : 'Mute',
                    icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
                    onPressed: () {
                      setState(() => _muted = !_muted);
                      _live.setMuted(_muted);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _streamControls() => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SegmentedButton<StreamQuality>(
        showSelectedIcon: false,
        segments: [for (final q in StreamQuality.values) ButtonSegment(value: q, label: Text(q.label))],
        selected: {_quality},
        onSelectionChanged: (s) {
          setState(() => _quality = s.first);
          _play();
        },
      ),
      IconButton.outlined(tooltip: 'Reload stream', onPressed: _play, icon: const Icon(Icons.refresh)),
      IconButton.outlined(tooltip: 'Snapshot', onPressed: _snapshot, icon: const Icon(Icons.photo_camera_outlined)),
      PopupMenuButton<StreamProtocol>(
        tooltip: 'Copy stream link',
        onSelected: _copyLink,
        itemBuilder: (_) => [
          for (final p in [StreamProtocol.hls, StreamProtocol.flv, StreamProtocol.rtmp, StreamProtocol.ezopen])
            PopupMenuItem(value: p, child: Text('Copy ${p.label} link')),
        ],
        child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.link)),
      ),
    ],
  );

  Widget _encryptionBanner() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFFFEF4E6), borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, color: Color(0xFFB54708)),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Video encryption is on. Cloud streams need the verification code, '
            'or encryption turned off.',
            style: TextStyle(color: Color(0xFFB54708)),
          ),
        ),
        TextButton(onPressed: () => _menu('encrypt-off'), child: const Text('Turn off')),
      ],
    ),
  );

  Widget _channelPicker() => SegmentedButton<int>(
    showSelectedIcon: false,
    segments: [
      for (final (i, c) in _channels.indexed) ButtonSegment(value: c.no, label: Text('Lens ${i + 1}'), tooltip: c.name),
    ],
    selected: {_channel},
    onSelectionChanged: (s) {
      setState(() => _channel = s.first);
      _play();
    },
  );

  Widget _ptzPad() {
    Widget btn(PtzDirection d, IconData icon) {
      final active = _moving == d;
      return Listener(
        onPointerDown: (_) => _ptz(d),
        onPointerUp: (_) => _ptz(null),
        onPointerCancel: (_) => _ptz(null),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: active ? Palette.ink : Palette.muted,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: active ? Colors.white : Palette.ink),
        ),
      );
    }

    const gap = SizedBox(width: 8, height: 8);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            btn(PtzDirection.upLeft, Icons.north_west),
            gap,
            btn(PtzDirection.up, Icons.keyboard_arrow_up),
            gap,
            btn(PtzDirection.upRight, Icons.north_east),
          ],
        ),
        gap,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            btn(PtzDirection.left, Icons.keyboard_arrow_left),
            gap,
            SizedBox(
              width: 64,
              height: 64,
              child: Icon(Icons.videocam_outlined, color: _moving == null ? Palette.mutedText : Palette.signal),
            ),
            gap,
            btn(PtzDirection.right, Icons.keyboard_arrow_right),
          ],
        ),
        gap,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            btn(PtzDirection.downLeft, Icons.south_west),
            gap,
            btn(PtzDirection.down, Icons.keyboard_arrow_down),
            gap,
            btn(PtzDirection.downRight, Icons.south_east),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 0, label: Text('Slow')),
            ButtonSegment(value: 1, label: Text('Normal')),
            ButtonSegment(value: 2, label: Text('Fast')),
          ],
          selected: {_ptzSpeed},
          onSelectionChanged: (s) => setState(() => _ptzSpeed = s.first),
        ),
        const SizedBox(height: 6),
        const Text(
          'Press and hold to move. On dual-lens cameras only one lens pans — try each lens.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Palette.mutedText),
        ),
      ],
    );
  }

  Widget _info() {
    final d = _device;
    final rows = <(String, String)>[
      ('Status', d.online ? 'Online' : 'Offline'),
      ('Serial', serial),
      if (d.model.isNotEmpty) ('Model', d.model),
      if (d.firmware.isNotEmpty) ('Firmware', d.firmware),
      ('Lenses / channels', '${_channels.length}'),
      (
        'Video encryption',
        switch (d.encrypted) {
          true => 'On',
          false => 'Off',
          null => 'Unknown',
        },
      ),
      ('Verification code', lab.codeFor(serial) == null ? 'Not saved' : 'Saved on this device'),
      ('Stream', '${_live.transport} · ${_quality.label}'),
    ];
    return Column(
      children: [
        for (final (k, v) in rows) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(k, style: const TextStyle(color: Palette.mutedText)),
                ),
                Text(v, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const Divider(),
        ],
      ],
    );
  }
}
