enum MorphDeviceType {
  laptop,
  desktop,
  phone,
  tablet,
  smartwatch,
  headphones,
  bleBeacon,
  unknown,
}

enum MorphDeviceOs { android, linux, windows, macos, ios, web, unknown }

enum DeviceTrustStatus { untrusted, pendingApproval, trusted, revoked }

class MorphDevice {
  const MorphDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.os,
    this.trustStatus = DeviceTrustStatus.untrusted,
    this.isOnline = false,
    this.isCdmAssociated = false,
    this.cdmAssociationId,
    this.macAddress,
    this.hostAddress,
    this.port,
    this.batteryPercent,
    this.lastSeenAt,
    this.capabilities = const <String>[],
  });

  final String id;
  final String name;
  final MorphDeviceType type;
  final MorphDeviceOs os;
  final DeviceTrustStatus trustStatus;
  final bool isOnline;
  final bool isCdmAssociated;
  final int? cdmAssociationId;
  final String? macAddress;
  final String? hostAddress;
  final int? port;
  final int? batteryPercent;
  final DateTime? lastSeenAt;
  final List<String> capabilities;

  MorphDevice copyWith({
    String? name,
    DeviceTrustStatus? trustStatus,
    bool? isOnline,
    bool? isCdmAssociated,
    int? cdmAssociationId,
    String? macAddress,
    String? hostAddress,
    int? port,
    int? batteryPercent,
    DateTime? lastSeenAt,
    List<String>? capabilities,
  }) {
    return MorphDevice(
      id: id,
      name: name ?? this.name,
      type: type,
      os: os,
      trustStatus: trustStatus ?? this.trustStatus,
      isOnline: isOnline ?? this.isOnline,
      isCdmAssociated: isCdmAssociated ?? this.isCdmAssociated,
      cdmAssociationId: cdmAssociationId ?? this.cdmAssociationId,
      macAddress: macAddress ?? this.macAddress,
      hostAddress: hostAddress ?? this.hostAddress,
      port: port ?? this.port,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      capabilities: capabilities ?? this.capabilities,
    );
  }
}

