import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'companion_platform_adapter.dart';

class MethodChannelCdmAdapter implements CompanionPlatformAdapter {
  static const MethodChannel _channel = MethodChannel('dev.morph.app/cdm');
  static const EventChannel _events =
      EventChannel('dev.morph.app/cdm_presence');

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<PlatformCapabilities> getCapabilities() async {
    if (!_isAndroid) {
      return PlatformCapabilities(
        platformName: kIsWeb ? 'web' : defaultTargetPlatform.name,
        supportsCdm: false,
        supportsLocalWebSockets: true,
        supportsSystemTheme:
            !kIsWeb && defaultTargetPlatform == TargetPlatform.linux,
        notes: 'Android CDM is only available on Android API 26+. '
            'Using LAN WebSocket/mDNS companion discovery.',
      );
    }

    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getCapabilities');
      return PlatformCapabilities(
        platformName: 'android',
        supportsCdm: (result?['supportsCdm'] as bool?) ?? false,
        supportsLocalWebSockets: true,
        supportsSystemTheme: false,
        notes: (result?['notes'] as String?) ?? '',
      );
    } on MissingPluginException {
      return const PlatformCapabilities(
        platformName: 'android',
        supportsCdm: false,
        supportsLocalWebSockets: true,
        supportsSystemTheme: false,
        notes: 'Native CDM channel not registered.',
      );
    }
  }

  @override
  Future<List<CdmAssociationInfo>> getAssociations() async {
    if (!_isAndroid) return const [];
    final raw =
        await _channel.invokeListMethod<Map<Object?, Object?>>('getAssociations');
    if (raw == null) return const [];
    return raw.map(CdmAssociationInfo.fromMap).toList();
  }

  @override
  Future<CdmAssociationInfo?> requestAssociation({
    String? deviceNameFilter,
  }) async {
    if (!_isAndroid) return null;
    final map = await _channel.invokeMapMethod<Object?, Object?>(
      'requestAssociation',
      <String, dynamic>{'deviceNameFilter': deviceNameFilter},
    );
    return map == null ? null : CdmAssociationInfo.fromMap(map);
  }

  @override
  Future<void> disassociate(int associationId) async {
    if (!_isAndroid) return;
    await _channel.invokeMethod<void>(
      'disassociate',
      <String, dynamic>{'associationId': associationId},
    );
  }

  @override
  Future<bool> startObservingPresence(int associationId) async {
    if (!_isAndroid) return false;
    final ok = await _channel.invokeMethod<bool>(
      'startObservingPresence',
      <String, dynamic>{'associationId': associationId},
    );
    return ok ?? false;
  }

  @override
  Stream<CdmPresenceEvent> presenceEvents() {
    if (!_isAndroid) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => CdmPresenceEvent.fromMap(event as Map<Object?, Object?>));
  }
}

