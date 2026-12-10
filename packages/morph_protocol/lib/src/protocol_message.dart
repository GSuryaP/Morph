import 'dart:convert';

/// Versioned protocol envelope shared between Flutter clients and companion agents.
class MorphMessage {
  const MorphMessage({
    required this.type,
    required this.deviceId,
    required this.timestampMs,
    required this.nonce,
    this.version = 1,
    this.payload = const <String, dynamic>{},
  });

  final int version;
  final String type;
  final String deviceId;
  final int timestampMs;
  final String nonce;
  final Map<String, dynamic> payload;

  factory MorphMessage.fromJson(Map<String, dynamic> json) {
    return MorphMessage(
      version: (json['version'] as int?) ?? 1,
      type: json['type'] as String,
      deviceId: json['device_id'] as String,
      timestampMs: json['timestamp_ms'] as int,
      nonce: json['nonce'] as String,
      payload: Map<String, dynamic>.from(
        (json['payload'] as Map?) ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': version,
        'type': type,
        'device_id': deviceId,
        'timestamp_ms': timestampMs,
        'nonce': nonce,
        'payload': payload,
      };

  String encode() => jsonEncode(toJson());

  static MorphMessage decode(String raw) =>
      MorphMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

abstract final class MorphMessageTypes {
  static const String pairRequest = 'pair.request';
  static const String pairAck = 'pair.ack';
  static const String authChallenge = 'auth.challenge';
  static const String authVerify = 'auth.verify';
  static const String authResult = 'auth.result';
  static const String heartbeat = 'heartbeat';
  static const String devicePresence = 'device.presence';
  static const String profileActivate = 'profile.activate';
  static const String commandExecute = 'command.execute';
  static const String commandResult = 'command.result';
  static const String error = 'error';
}

