//
//  EntitlementService.swift
//  Core
//
//  Created by Codex on 2026/08/01.
//

import Foundation

public struct ActiveEntitlement: Equatable {
  public let key: MonetizationEntitlementKey
  public let productID: String
  public let status: PurchaseLedgerStatus
  public let remainingCount: Int
  public let grantedAt: Date?
  public let expiresAt: Date?

  public init(
    key: MonetizationEntitlementKey,
    productID: String,
    status: PurchaseLedgerStatus = .granted,
    remainingCount: Int,
    grantedAt: Date? = nil,
    expiresAt: Date? = nil
  ) {
    self.key = key
    self.productID = productID
    self.status = status
    self.remainingCount = remainingCount
    self.grantedAt = grantedAt
    self.expiresAt = expiresAt
  }
}

public struct EntitlementConsumptionResult: Equatable {
  public let request: EntitlementConsumptionRequest
  public let ledgerRecord: PurchaseLedgerRecord
  public let remainingCount: Int
  public let isDuplicateRequest: Bool

  public init(
    request: EntitlementConsumptionRequest,
    ledgerRecord: PurchaseLedgerRecord,
    remainingCount: Int,
    isDuplicateRequest: Bool
  ) {
    self.request = request
    self.ledgerRecord = ledgerRecord
    self.remainingCount = remainingCount
    self.isDuplicateRequest = isDuplicateRequest
  }
}

public enum EntitlementServiceError: Error, Equatable {
  case unknownEntitlement
  case inactiveEntitlement(MonetizationEntitlementKey)
  case consumptionFailed(String)
}

public protocol EntitlementService {
  func activeEntitlements() async throws -> [ActiveEntitlement]
  func consume(_ request: EntitlementConsumptionRequest) async throws -> EntitlementConsumptionResult
}

public final class PreviewEntitlementService: EntitlementService {
  private var active: [MonetizationEntitlementKey: Int]
  private var consumed: [String: EntitlementConsumptionResult]

  public init(
    active: [MonetizationEntitlementKey: Int] = [:],
    consumed: [String: EntitlementConsumptionResult] = [:]
  ) {
    self.active = active
    self.consumed = consumed
  }

  public func activeEntitlements() async throws -> [ActiveEntitlement] {
    active.map { key, count in
      ActiveEntitlement(
        key: key,
        productID: key.previewProductID,
        remainingCount: count
      )
    }
  }

  public func consume(_ request: EntitlementConsumptionRequest) async throws -> EntitlementConsumptionResult {
    guard request.entitlementKey != .unknown else {
      throw EntitlementServiceError.unknownEntitlement
    }

    if let existing = consumed[request.idempotencyKey] {
      return EntitlementConsumptionResult(
        request: existing.request,
        ledgerRecord: existing.ledgerRecord,
        remainingCount: existing.remainingCount,
        isDuplicateRequest: true
      )
    }

    let remaining = active[request.entitlementKey, default: 0]
    guard remaining > 0 else {
      throw EntitlementServiceError.inactiveEntitlement(request.entitlementKey)
    }

    let nextRemaining = max(remaining - 1, 0)
    active[request.entitlementKey] = nextRemaining

    let result = EntitlementConsumptionResult(
      request: request,
      ledgerRecord: PurchaseLedgerRecord(
        transactionID: request.idempotencyKey,
        productID: request.productID,
        entitlementKey: request.entitlementKey,
        status: .consumed,
        sourceSurface: request.sourceSurface,
        experimentID: request.experimentID,
        purchasedAt: nil,
        expiresAt: nil
      ),
      remainingCount: nextRemaining,
      isDuplicateRequest: false
    )

    consumed[request.idempotencyKey] = result
    return result
  }
}

private extension MonetizationEntitlementKey {
  var previewProductID: String {
    switch self {
    case .extraDailyBatchAvailable:
      return MonetizationCatalog.extraDailyBatch.productID
    case .priorityLikeAvailable:
      return MonetizationCatalog.priorityLike.productID
    case .incomingLikesPreviewAvailable:
      return MonetizationCatalog.seeIncomingLikes.productID
    case .unknown:
      return "unknown"
    }
  }
}
