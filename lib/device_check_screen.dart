import 'package:flutter/material.dart';

import 'diagnostics.dart';
import 'l10n.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

/// "Check this device" — the parent-facing face of [DeviceCheck].
///
/// It exists because the things most likely to break in a release build (R8
/// stripping a plugin, a font missing from the bundle, a folder that cannot be
/// written) fail silently and only on a real phone. A parent or a tester can
/// open this, see five ticks, and know the build is good on this handset.
class DeviceCheckScreen extends StatefulWidget {
  const DeviceCheckScreen({super.key, this.check});

  /// Injectable for tests; the real screen builds its own.
  final DeviceCheck? check;

  @override
  State<DeviceCheckScreen> createState() => _DeviceCheckScreenState();
}

class _DeviceCheckScreenState extends State<DeviceCheckScreen> {
  List<ProbeResult>? _results;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    if (_running) return;
    setState(() => _running = true);
    final results = await (widget.check ?? DeviceCheck()).run();
    if (!mounted) return;
    setState(() {
      _results = results;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('parents.deviceCheck')),
        actions: [
          IconButton(
            tooltip: ui('Run again'),
            onPressed: _running ? null : _run,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Screen3D(
        accent: 'gallery',
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                ui('This checks the parts of a release build that fail '
                    'silently: fonts, the picture folder, saved settings, '
                    'sound and the bucket fill. Nothing is sent anywhere.'),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              if (results == null)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                for (final result in results) _row(result),
              const SizedBox(height: 16),
              if (results != null)
                Text(
                  results.every((r) => r.passed)
                      ? ui('All good on this device.')
                      : ui('Something above failed — that build is not ready.'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(ProbeResult result) {
    final (icon, colour) = switch (result.status) {
      ProbeStatus.ok => (Icons.check_circle_rounded, const Color(0xFF2E9E5B)),
      ProbeStatus.failed => (Icons.error_rounded, const Color(0xFFD3423A)),
      ProbeStatus.skipped => (Icons.remove_circle_outline, K3D.inkSoft),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colour, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ui(result.name),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                Text(result.detail, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
