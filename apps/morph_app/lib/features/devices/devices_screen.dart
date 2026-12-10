import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_platform/morph_platform.dart';
import 'package:morph_protocol/morph_protocol.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/providers.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  final _hostController = TextEditingController(text: '127.0.0.1:8765');
  final _pinController = TextEditingController();
  final List<String> _logs = <String>[];

  List<CdmAssociationInfo> _associations = const [];
  StreamSubscription<CdmPresenceEvent>? _presenceSub;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _wsSub;
  bool _wsConnected = false;
  String? _sessionToken;

  @override
  void initState() {
    super.initState();
    _refreshAssociations();
    _presenceSub = ref
        .read(platformAdapterProvider)
        .presenceEvents()
        .listen((event) {
      _addLog(
        'CDM Presence: id=${event.associationId} '
        'appeared=${event.appeared} (${event.displayName ?? "unknown"})',
      );
    });
  }

  @override
  void dispose() {
    _presenceSub?.cancel();
    _wsSub?.cancel();
    _channel?.sink.close();
    _hostController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _addLog(String message) {
    if (!mounted) return;
    setState(() {
      _logs.insert(0, '[${TimeOfDay.now().format(context)}] $message');
      if (_logs.length > 30) _logs.removeLast();
    });
  }

  Future<void> _refreshAssociations() async {
    final list = await ref.read(platformAdapterProvider).getAssociations();
    if (!mounted) return;
    setState(() => _associations = list);
  }

  Future<void> _associateDevice() async {
    try {
      final info =
          await ref.read(platformAdapterProvider).requestAssociation();
      if (info != null) {
        _addLog('CDM Associated: ${info.displayName} (id=${info.id})');
        await ref
            .read(platformAdapterProvider)
            .startObservingPresence(info.id);
        await _refreshAssociations();
      } else {
        _addLog('CDM Association cancelled or unsupported on this platform.');
      }
    } catch (e) {
      _addLog('CDM Error: $e');
    }
  }

  void _connectAgent() {
    final uri = Uri.parse('ws://${_hostController.text.trim()}');
    _wsSub?.cancel();
    _channel?.sink.close();

    final channel = WebSocketChannel.connect(uri);
    _channel = channel;
    setState(() {
      _wsConnected = true;
      _sessionToken = null;
    });
    _addLog('Connecting to Linux Agent at $uri...');

    _wsSub = channel.stream.listen(
      (data) {
        _addLog('Agent <- $data');
        try {
          final decoded = jsonDecode(data as String) as Map<String, dynamic>;
          if (decoded['type'] == MorphMessageTypes.pairAck) {
            final payload = decoded['payload'] as Map<String, dynamic>?;
            if (payload?['accepted'] == true && payload?['token'] is String) {
              setState(() => _sessionToken = payload!['token'] as String);
              _addLog('Paired! Authenticated session token stored.');
            }
          }
        } catch (_) {}
      },
      onError: (err) {
        _addLog('WS Error: $err');
        if (mounted) {
          setState(() {
            _wsConnected = false;
            _sessionToken = null;
          });
        }
      },
      onDone: () {
        _addLog('WS Disconnected');
        if (mounted) {
          setState(() {
            _wsConnected = false;
            _sessionToken = null;
          });
        }
      },
    );

    final pairMsg = MorphMessage(
      type: MorphMessageTypes.pairRequest,
      deviceId: 'flutter-client',
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      nonce: DateTime.now().microsecondsSinceEpoch.toString(),
      payload: {
        'device_name': 'Morph Flutter Client',
        'pairing_pin': _pinController.text.trim(),
      },
    );
    channel.sink.add(pairMsg.encode());
  }

  void _sendHeartbeat() {
    if (_channel == null || !_wsConnected || _sessionToken == null) return;
    final msg = MorphMessage(
      type: MorphMessageTypes.heartbeat,
      deviceId: 'flutter-client',
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      nonce: DateTime.now().microsecondsSinceEpoch.toString(),
      payload: {'token': _sessionToken},
    );
    _channel!.sink.add(msg.encode());
    _addLog('Client -> heartbeat');
  }

  void _setLinuxTheme(String scheme) {
    if (_channel == null || !_wsConnected || _sessionToken == null) return;
    final msg = MorphMessage(
      type: MorphMessageTypes.commandExecute,
      deviceId: 'flutter-client',
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      nonce: DateTime.now().microsecondsSinceEpoch.toString(),
      payload: {
        'token': _sessionToken,
        'command': 'system.theme.set',
        'args': {'color_scheme': scheme},
      },
    );
    _channel!.sink.add(msg.encode());
    _addLog('Client -> system.theme.set ($scheme)');
  }

  @override
  Widget build(BuildContext context) {
    final isPaired = _wsConnected && _sessionToken != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Companion Device Hub')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Android Companion Device Manager (CDM)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _associateDevice,
                        icon: const Icon(Icons.bluetooth_searching),
                        label: const Text('Associate Companion'),
                      ),
                      OutlinedButton(
                        onPressed: _refreshAssociations,
                        child: const Text('Refresh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_associations.isEmpty)
                    const Text('No CDM associations found on this device.')
                  else
                    ..._associations.map(
                      (a) => ListTile(
                        dense: true,
                        title: Text(a.displayName),
                        subtitle: Text(
                          'ID: ${a.id} • MAC: ${a.macAddress ?? "N/A"}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Linux Companion Agent (LAN WebSocket)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hostController,
                    decoration: const InputDecoration(
                      labelText: 'Agent Host:Port',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _pinController,
                    decoration: const InputDecoration(
                      labelText: 'Pairing PIN (from agent console)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _connectAgent,
                        icon: const Icon(Icons.link_rounded),
                        label: Text(isPaired ? 'Paired' : 'Pair & Connect'),
                      ),
                      OutlinedButton(
                        onPressed: isPaired ? _sendHeartbeat : null,
                        child: const Text('Send Heartbeat'),
                      ),
                      OutlinedButton(
                        onPressed:
                            isPaired ? () => _setLinuxTheme('prefer-dark') : null,
                        child: const Text('GNOME Dark'),
                      ),
                      OutlinedButton(
                        onPressed:
                            isPaired ? () => _setLinuxTheme('prefer-light') : null,
                        child: const Text('GNOME Light'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Event Log',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_logs.isEmpty)
                    const Text('No events yet.')
                  else
                    ..._logs.map(
                      (l) => Text(
                        l,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
