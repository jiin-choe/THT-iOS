//
//  MonetizationEntitlement.swift
//  Core
//
//  Created by Codex on 2026/08/01.
//

import Foundation

public enum MonetizationEntitlementKey: String, Equatable {
  case extraDailyBatchAvailable = "extra_daily_batch_available"
  case priorityLikeAvailable = "priority_like_available"
  case incomingLikesPreviewAvailable = "incoming_likes_preview_available"
  case unknown = "unknown"
}

public enum PurchaseLedgerStatus: String, Equatable {
  case pending
  case verified
  case granted
  case consumed
  case revoked
  case refunded
  case failed
}

public struct PurchaseLedgerRecord: Equatable {
  public let transactionID: String
  public let originalTransactionID: String?
  public let productID: String
  public let entitlementKey: MonetizationEntitlementKey
  public let status: PurchaseLedgerStatus
  public let sourceSurface: String
  public let experimentID: String
  public let purchasedAt: Date?
  public let expiresAt: Date?

  public init(
    transactionID: String,
    originalTransactionID: String? = nil,
    productID: String,
    entitlementKey: MonetizationEntitlementKey,
    status: PurchaseLedgerStatus,
    sourceSurface: String,
    experimentID: String,
    purchasedAt: Date? = nil,
    expiresAt: Date? = nil
  ) {
    self.transactionID = transactionID
    self.originalTransactionID = originalTransactionID
    self.productID = productID
    self.entitlementKey = entitlementKey
    self.status = status
    self.sourceSurface = sourceSurface
    self.experimentID = experimentID
    self.purchasedAt = purchasedAt
    self.expiresAt = expiresAt
  }
}

public struct EntitlementConsumptionRequest: Equatable {
  public let entitlementKey: MonetizationEntitlementKey
  public let productID: String
  public let sourceSurface: String
  public let experimentID: String
  public let idempotencyKey: String
  public let topicID: String?
  public let cursorIndex: Int?

  public init(
    entitlementKey: MonetizationEntitlementKey,
    productID: String,
    sourceSurface: String,
    experimentID: String,
    idempotencyKey: String,
    topicID: String? = nil,
    cursorIndex: Int? = nil
  ) {
    self.entitlementKey = entitlementKey
    self.productID = productID
    self.sourceSurface = sourceSurface
    self.experimentID = experimentID
    self.idempotencyKey = idempotencyKey
    self.topicID = topicID
    self.cursorIndex = cursorIndex
  }
}

public extension MonetizationOffer {
  var entitlementKey: MonetizationEntitlementKey {
    switch productID {
    case MonetizationCatalog.extraDailyBatch.productID:
      return .extraDailyBatchAvailable
    case MonetizationCatalog.priorityLike.productID:
      return .priorityLikeAvailable
    case MonetizationCatalog.seeIncomingLikes.productID:
      return .incomingLikesPreviewAvailable
    default:
      return .unknown
    }
  }

  func consumptionRequest(
    idempotencyKey: String,
    topicID: String? = nil,
    cursorIndex: Int? = nil
  ) -> EntitlementConsumptionRequest {
    EntitlementConsumptionRequest(
      entitlementKey: entitlementKey,
      productID: productID,
      sourceSurface: surface,
      experimentID: experimentID,
      idempotencyKey: idempotencyKey,
      topicID: topicID,
      cursorIndex: cursorIndex
    )
  }
}
