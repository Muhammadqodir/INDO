import 'package:flutter/material.dart';

import '../ezviz/ezviz_api.dart';
import '../main.dart';

/// Every INDO API call with its result (EZVIZ code when EZVIZ answered) — the point of a test app.
/// Secrets (AppSecret, token, verification codes) are masked.
class LogScreen extends StatelessWidget {
  const LogScreen({super.key, required this.api});
  final ServerApi api;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API log'),
        actions: [
          IconButton(tooltip: 'Clear', icon: const Icon(Icons.delete_outline), onPressed: () => api.log.value = []),
        ],
      ),
      body: ValueListenableBuilder<List<ApiLogEntry>>(
        valueListenable: api.log,
        builder: (context, entries, _) {
          if (entries.isEmpty) {
            return const Center(
              child: Text('No calls yet', style: TextStyle(color: Palette.mutedText)),
            );
          }
          final list = entries.reversed.toList();
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, i) => _Entry(list[i]),
          );
        },
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.e);
  final ApiLogEntry e;

  @override
  Widget build(BuildContext context) {
    const mono = TextStyle(fontFamily: 'Menlo', fontFamilyFallback: ['monospace'], fontSize: 12);
    final t = e.at;
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';
    return ExpansionTile(
      dense: true,
      leading: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: e.ok ? Palette.online.withValues(alpha: .12) : Palette.danger.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(e.code ?? '—', style: mono.copyWith(color: e.ok ? Palette.online : Palette.danger)),
      ),
      title: Text(e.path, style: mono.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('$time${e.ms == null ? '' : ' · ${e.ms} ms'}${e.message == null ? '' : ' · ${e.message}'}'),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        SelectableText('params: ${e.params}', style: mono),
        if (e.body != null) ...[const SizedBox(height: 8), SelectableText(e.body!, style: mono)],
      ],
    );
  }
}
