class CdmAssociationInfo {
  const CdmAssociationInfo({
    required this.id,
    required this.displayName,
    this.macAddress,
    this.deviceProfile,
  });

  final int id;
  final String displayName;
  final String? macAddress;
  final String? deviceProfile;

  factory CdmAssociationInfo.fromMap(Map<Object?, Object?> map) {
    return CdmAssociationInfo(
      id: (map['id'] as int?) ?? -1,
      displayName: (map['displayName'] as String?) ?? 'Unknown Device',
      macAddress: map['macAddress'] as String?,
      deviceProfile: map['deviceProfile'] as String?,
    );
  }
}

class CdmPresenceEvent {
  const CdmPresenceEvent({
    required this.appeared,
    required this.associationId,
    this.displayName,
    this.macAddress,
  });

  final bool appeared;
  final int associationId;
  final String? displayName;
  final String? macAddress;

  factory CdmPresenceEvent.fromMap(Map<Object?, Object?> map) {
    return CdmPresenceEvent(
      appeared: (map['appeared'] as bool?) ?? false,
      associationId: (map['associationId'] as int?) ?? -1,
      displayName: map['displayName'] as String?,
      macAddress: map['macAddress'] as String?,
    );
  }
}

class PlatformCapabilities {
  const PlatformCapabilities({
    required this.platformName,
    required this.supportsCdm,
    required this.supportsLocalWebSockets,
    required this.supportsSystemTheme,
    this.notes = '',
  });

  final String platformName;
  final bool supportsCdm;
  final bool supportsLocalWebSockets;
  final bool supportsSystemTheme;
  final String notes;
}

abstract class CompanionPlatformAdapter {
  Future<PlatformCapabilities> getCapabilities();
  Future<List<CdmAssociationInfo>> getAssociations();
  Future<CdmAssociationInfo?> requestAssociation({String? deviceNameFilter});
  Future<void> disassociate(int associationId);
  Future<bool> startObservingPresence(int associationId);
  Stream<CdmPresenceEvent> presenceEvents();
}

