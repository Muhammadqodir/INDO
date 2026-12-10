import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../ui/widgets.dart';
import 'live_panel.dart';

/// Full-screen live view in landscape; "next camera" cycles the project's cameras.
class CameraFullPage extends ConsumerStatefulWidget {
  const CameraFullPage({super.key, required this.serial, this.projectId});
  final String serial;
  final int? projectId;

  @override
  ConsumerState<CameraFullPage> createState() => _CameraFullPageState();
}

class _CameraFullPageState extends ConsumerState<CameraFullPage> {
  late String _serial = widget.serial;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight, DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final list = widget.projectId == null ? null : ref.watch(projectCamerasProvider(widget.projectId!)).value;
    final cam = list?.where((c) => c.serial == _serial).firstOrNull;
    final i = list?.indexWhere((c) => c.serial == _serial) ?? -1;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: LivePanel(
              key: ValueKey(_serial),
              serial: _serial,
              name: cam?.name ?? _serial,
              channel: cam?.channel ?? 1,
              online: cam?.isOnline,
              snapshotUrl: cam?.latestSnapshotUrl,
              statusChangedAt: cam?.statusChangedAt,
              fullscreen: true,
              onFullscreen: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            top: pad.top + 8,
            right: pad.right + 8,
            child: Row(
              children: [
                if (list != null && list.length > 1)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white, backgroundColor: const Color(0x73000000)),
                    onPressed: () => setState(() => _serial = list[(i + 1) % list.length].serial),
                    icon: const Icon(LucideIcons.skipForward, size: 18),
                    label: Text(l.nextCamera),
                  ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(backgroundColor: const Color(0x73000000)),
                  icon: const Icon(LucideIcons.x, color: Colors.white),
                  tooltip: l.close,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
