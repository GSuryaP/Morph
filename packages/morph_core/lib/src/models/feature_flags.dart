/// Phase-gated feature flags so incomplete modules remain safely disabled.
class FeatureFlags {
  const FeatureFlags({
    this.enableCdmPrototype = true,
    this.enableLinuxAgentClient = true,
    this.enableAutomationPreview = true,
    this.enableCloudSync = false,
    this.enableNotificationMirroring = false,
    this.enableRecommendations = false,
  });

  final bool enableCdmPrototype;
  final bool enableLinuxAgentClient;
  final bool enableAutomationPreview;
  final bool enableCloudSync;
  final bool enableNotificationMirroring;
  final bool enableRecommendations;
}

