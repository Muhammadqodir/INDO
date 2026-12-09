import 'package:flutter/material.dart';

import '../lab_controller.dart';
import '../main.dart';

/// EZVIZ Open Platform keys, saved encrypted on the INDO server. The server
/// checks them with EZVIZ before saving; the secret is never shown again.
class EzvizKeysSheet extends StatefulWidget {
  const EzvizKeysSheet({super.key, required this.lab});
  final LabController lab;

  @override
  State<EzvizKeysSheet> createState() => _EzvizKeysSheetState();
}

class _EzvizKeysSheetState extends State<EzvizKeysSheet> {
  final _key = TextEditingController();
  final _secret = TextEditingController();
  late final Future<EzvizSettings> _current = widget.lab.ezvizSettings();
  String? _region; // null = auto-detect
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _key.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _key.text.trim();
    final secret = _secret.text.trim();
    if (key.isEmpty || secret.isEmpty) {
      setState(() => _error = 'Enter both AppKey and AppSecret.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await widget.lab.saveEzvizKeys(key, secret, region: _region);
      if (mounted) Navigator.pop(context, ezvizRegions[saved.region] ?? saved.region ?? '');
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('EZVIZ keys', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          FutureBuilder<EzvizSettings>(
            future: _current,
            builder: (context, snap) {
              final s = snap.data;
              final status = switch (s) {
                null when snap.hasError => 'Could not read the current keys.',
                null => 'Checking…',
                EzvizSettings(configured: false) => 'Not set yet.',
                _ =>
                  'Current AppKey ${s.appKey}, region ${ezvizRegions[s.region] ?? s.region}'
                      '${s.source == 'env' ? ' (from server environment)' : ''}.',
              };
              return Text(
                '$status From open.ezvizlife.com → your application. Saved encrypted on the INDO server; '
                'the secret is never shown again.',
                style: const TextStyle(color: Palette.mutedText),
              );
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: _region,
            decoration: const InputDecoration(labelText: 'Region'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Auto-detect')),
              for (final e in ezvizRegions.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: _busy ? null : (v) => setState(() => _region = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _key,
            decoration: const InputDecoration(labelText: 'AppKey'),
            autocorrect: false,
            enabled: !_busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _secret,
            decoration: const InputDecoration(labelText: 'AppSecret'),
            obscureText: true,
            autocorrect: false,
            enabled: !_busy,
            onSubmitted: (_) => _save(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Palette.danger)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Check and save'),
          ),
        ],
      ),
    );
  }
}
