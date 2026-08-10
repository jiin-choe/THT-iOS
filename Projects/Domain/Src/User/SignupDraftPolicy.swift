import Foundation

import Core

public enum SignupDraftPolicy {
  public static let schemaVersion = 1
  public static let retentionInterval: TimeInterval = 7 * 24 * 60 * 60

  static let key = "pending-user"
  static let initializationMarker = "secure_signup_draft_v1_initialized"

  public static func makeStore(
    dataStore: SecureDataStore? = nil,
    now: @escaping () -> Date = Date.init
  ) -> SecureExpiringModelStore<PendingUser> {
    let bundleID = Bundle.main.bundleIdentifier ?? "com.tht.falling"
    let secureStore = dataStore ?? KeychainDataStore(
      service: "\(bundleID).signup-draft.v1"
    )
    return SecureExpiringModelStore(
      dataStore: secureStore,
      key: key,
      schemaVersion: schemaVersion,
      retentionInterval: retentionInterval,
      now: now
    )
  }
}
