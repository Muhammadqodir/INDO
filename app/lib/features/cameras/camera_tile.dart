import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/media.dart';
import '../../ui/widgets.dart';

/// 16:9 camera preview: last snapshot with LIVE badge, name and a play button.
class CameraTile extends StatelessWidget {
  const CameraTile({super.key, required this.name, this.snapshotUrl, this.online, required this.onTap});
  final String name;
  final String? snapshotUrl;
  final bool? online;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final off = online == false;
    return Pressable(
      onTap: onTap,
      radius: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (snapshotUrl != null) NetImage(snapshotUrl) else const ColoredBox(color: C.primary),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0x00000000), Color(0x99000000)],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: off ? Pill(context.l.offline, tone: Tone.neutral, dot: C.muted2) : Pill(context.l.live, tone: Tone.red, dot: Colors.white),
              ),
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: Color(0x66000000), shape: BoxShape.circle),
                  child: Icon(off ? LucideIcons.videoOff : LucideIcons.play, color: Colors.white, size: 26),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                    const Icon(LucideIcons.maximize2, color: Colors.white, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
