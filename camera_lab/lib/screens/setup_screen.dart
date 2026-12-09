import 'package:flutter/material.dart';

import '../ezviz/ezviz_api.dart';
import '../lab_controller.dart';
import '../main.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.lab});
  final LabController lab;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final _key = TextEditingController(text: widget.lab.appKey);
  final _secret = TextEditingController();
  late EzvizRegion _region = widget.lab.region;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _key.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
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
      await widget.lab.connect(appKey: key, appSecret: secret, region: _region);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          maxWidth: 460,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            children: [
              const Icon(Icons.videocam_outlined, size: 40),
              const SizedBox(height: 16),
              Text('Camera Lab', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'Test EZVIZ cameras for INDO sites: connect an EZVIZ Open Platform app, '
                'add cameras by serial number, watch live video and steer pan/tilt.',
                style: text.bodyMedium?.copyWith(color: Palette.mutedText),
              ),
              const SizedBox(height: 28),
              DropdownButtonFormField<EzvizRegion>(
                initialValue: _region,
                decoration: const InputDecoration(labelText: 'Region'),
                items: [for (final r in ezvizRegions) DropdownMenuItem(value: r, child: Text(r.label))],
                onChanged: _busy ? null : (r) => setState(() => _region = r!),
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
                onSubmitted: (_) => _connect(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: text.bodyMedium?.copyWith(color: Palette.danger)),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _connect,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Connect'),
              ),
              const SizedBox(height: 28),
              const _Steps(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.mutedText, height: 1.5);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Palette.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Where do I get these?\n'
        '1. Sign in at open.ezvizlife.com with the EZVIZ account that owns (or will own) the cameras.\n'
        '2. Create an application → copy its AppKey and AppSecret.\n'
        '3. Pick the region the account was registered in, or leave "Global" to auto-detect.\n\n'
        'Keys are stored only on this device.',
        style: style,
      ),
    );
  }
}
