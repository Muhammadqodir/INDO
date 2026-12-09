import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ezviz/ezviz_api.dart';
import '../lab_controller.dart';
import '../main.dart';
import 'camera_screen.dart';
import 'ezviz_keys_sheet.dart';
import 'log_screen.dart';

class CamerasScreen extends StatefulWidget {
  const CamerasScreen({super.key, required this.lab});
  final LabController lab;

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  late Future<List<EzvizDevice>> _devices = widget.lab.devices();

  Future<void> _reload() async {
    final next = widget.lab.devices();
    setState(() => _devices = next);
    await next.catchError((_) => <EzvizDevice>[]);
  }

  Future<void> _add() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddCameraSheet(lab: widget.lab),
    );
    if (added == true) _reload();
  }

  Future<void> _editKeys() async {
    final region = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => EzvizKeysSheet(lab: widget.lab),
    );
    if (region != null) {
      if (mounted) showMessage(context, 'EZVIZ keys saved on the server${region.isEmpty ? '' : ' · $region'}.');
      _reload();
    }
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Cameras and EZVIZ keys stay on the server.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok == true) widget.lab.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final lab = widget.lab;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cameras', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'API log',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LogScreen(api: lab.api))),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'keys' ? _editKeys() : _signOut(),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'keys', child: Text('EZVIZ keys')),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'out', child: Text('Sign out (${lab.user?.login})')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: Palette.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add camera'),
      ),
      body: Constrained(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<EzvizDevice>>(
            future: _devices,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final error = snap.error;
              if (error is EzvizException && error.code == 'not_configured') {
                return _Message(
                  icon: Icons.key_outlined,
                  title: 'Add EZVIZ keys',
                  body:
                      'Paste the AppKey and AppSecret of your EZVIZ Open Platform application once. '
                      'They are saved encrypted on the INDO server.',
                  action: FilledButton(onPressed: _editKeys, child: const Text('Add EZVIZ keys')),
                );
              }
              if (snap.hasError) {
                return _Message(
                  icon: Icons.error_outline,
                  title: 'Could not load cameras',
                  body: '${snap.error}',
                  action: OutlinedButton(onPressed: _reload, child: const Text('Retry')),
                );
              }
              final devices = snap.data!;
              if (devices.isEmpty) {
                return _Message(
                  icon: Icons.videocam_off_outlined,
                  title: 'No cameras yet',
                  body:
                      'Add one with the serial number and 6-letter verification code from the label under the camera.',
                  action: FilledButton(onPressed: _add, child: const Text('Add camera')),
                );
              }
              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: devices.length + 1,
                separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(indent: 72),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        '${devices.length} camera${devices.length == 1 ? '' : 's'} · ${lab.user?.name}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.mutedText),
                      ),
                    );
                  }
                  final d = devices[i - 1];
                  return ListTile(
                    leading: _StatusIcon(online: d.online),
                    title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text([d.serial, d.model].where((s) => s.isNotEmpty).join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraScreen(lab: lab, device: d),
                        ),
                      );
                      _reload();
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: Palette.muted, borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.videocam_outlined),
      ),
      Positioned(
        right: -2,
        bottom: -2,
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: online ? Palette.online : Palette.mutedText,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body, required this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(32, 96, 32, 32),
    children: [
      Icon(icon, size: 40, color: Palette.mutedText),
      const SizedBox(height: 16),
      Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(
        body,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Palette.mutedText),
      ),
      const SizedBox(height: 20),
      Center(child: action),
    ],
  );
}

class AddCameraSheet extends StatefulWidget {
  const AddCameraSheet({super.key, required this.lab});
  final LabController lab;

  @override
  State<AddCameraSheet> createState() => _AddCameraSheetState();
}

class _AddCameraSheetState extends State<AddCameraSheet> {
  final _serial = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _serial.dispose();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final serial = _serial.text.trim().toUpperCase();
    final code = _code.text.trim().toUpperCase();
    if (serial.isEmpty || code.length != 6) {
      setState(() => _error = 'Serial is required; the verification code is 6 letters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.lab.addDevice(serial, code, name: _name.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final upper = [UpperCaseFormatter(), FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'))];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add camera', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text(
            'From the label under the camera: "Serial number" (e.g. BC1234567) and the 6-letter "Verification code".',
            style: TextStyle(color: Palette.mutedText),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _serial,
            decoration: const InputDecoration(labelText: 'Serial number'),
            inputFormatters: upper,
            autocorrect: false,
            enabled: !_busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            decoration: const InputDecoration(labelText: 'Verification code'),
            inputFormatters: [...upper, LengthLimitingTextInputFormatter(6)],
            autocorrect: false,
            enabled: !_busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name (optional), e.g. "Block A — entrance"'),
            enabled: !_busy,
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Palette.danger)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
