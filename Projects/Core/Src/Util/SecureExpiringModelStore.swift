import Foundation
import Security

public protocol SecureDataStore {
  func save(_ data: Data, key: String) throws
  func fetch(key: String) throws -> Data?
  func remove(key: String) throws
}

public enum KeychainDataStoreError: Error {
  case status(OSStatus)
}

public final class KeychainDataStore: SecureDataStore {
  private let service: String

  public init(service: String) {
    self.service = service
  }

  public func save(_ data: Data, key: String) throws {
    let query = baseQuery(key: key)
    let updateStatus = SecItemUpdate(
      query as CFDictionary,
      [
        kSecValueData: data,
        kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
      ] as CFDictionary
    )
    if updateStatus == errSecSuccess { return }
    guard updateStatus == errSecItemNotFound else {
      throw KeychainDataStoreError.status(updateStatus)
    }

    var item = query
    item[kSecValueData as String] = data
    item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    let addStatus = SecItemAdd(item as CFDictionary, nil)
    guard addStatus == errSecSuccess else {
      throw KeychainDataStoreError.status(addStatus)
    }
  }

  public func fetch(key: String) throws -> Data? {
    var query = baseQuery(key: key)
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    query[kSecReturnData as String] = true

    var result: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let data = result as? Data else {
      throw KeychainDataStoreError.status(status)
    }
    return data
  }

  public func remove(key: String) throws {
    let status = SecItemDelete(baseQuery(key: key) as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
      throw KeychainDataStoreError.status(status)
    }
  }

  private func baseQuery(key: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: key,
      kSecUseDataProtectionKeychain as String: true
    ]
  }
}

public final class SecureExpiringModelStore<Model: Codable> {
  private struct Envelope: Codable {
    let schemaVersion: Int
    let savedAt: Date
    let expiresAt: Date
    let value: Model
  }

  private let dataStore: SecureDataStore
  private let key: String
  private let schemaVersion: Int
  private let retentionInterval: TimeInterval
  private let now: () -> Date
  private let encoder = JSONEncoder()
  private let decoder = JSONDecoder()

  public init(
    dataStore: SecureDataStore,
    key: String,
    schemaVersion: Int,
    retentionInterval: TimeInterval,
    now: @escaping () -> Date = Date.init
  ) {
    self.dataStore = dataStore
    self.key = key
    self.schemaVersion = schemaVersion
    self.retentionInterval = retentionInterval
    self.now = now
  }

  @discardableResult
  public func save(_ value: Model) -> Bool {
    let savedAt = now()
    let envelope = Envelope(
      schemaVersion: schemaVersion,
      savedAt: savedAt,
      expiresAt: savedAt.addingTimeInterval(retentionInterval),
      value: value
    )
    guard let data = try? encoder.encode(envelope) else { return false }
    do {
      try dataStore.save(data, key: key)
      return true
    } catch {
      return false
    }
  }

  public func fetch(
    onDiscard: ((Model) -> Void)? = nil,
    onCorrupt: (() -> Void)? = nil
  ) -> Model? {
    let storedData: Data?
    do {
      storedData = try dataStore.fetch(key: key)
    } catch {
      return nil
    }
    guard let storedData else { return nil }
    guard let envelope = try? decoder.decode(Envelope.self, from: storedData) else {
      try? dataStore.remove(key: key)
      onCorrupt?()
      return nil
    }

    let currentDate = now()
    let expectedExpiry = envelope.savedAt.addingTimeInterval(retentionInterval)
    let isValid = envelope.schemaVersion == schemaVersion
      && envelope.savedAt <= currentDate.addingTimeInterval(300)
      && abs(envelope.expiresAt.timeIntervalSince(expectedExpiry)) < 1
      && envelope.expiresAt > currentDate
    guard isValid else {
      try? dataStore.remove(key: key)
      onDiscard?(envelope.value)
      return nil
    }
    return envelope.value
  }

  public func remove() {
    try? dataStore.remove(key: key)
  }
}
