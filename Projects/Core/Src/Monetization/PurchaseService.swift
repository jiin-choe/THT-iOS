//
//  PurchaseService.swift
//  Core
//
//  Created by Codex on 2026/08/01.
//

import Foundation

public struct PurchaseProduct: Equatable {
  public let offer: MonetizationOffer
  public let displayName: String
  public let description: String
  public let priceText: String

  public init(
    offer: MonetizationOffer,
    displayName: String,
    description: String,
    priceText: String
  ) {
    self.offer = offer
    self.displayName = displayName
    self.description = description
    self.priceText = priceText
  }
}

public struct PurchaseEntitlement: Equatable {
  public let productID: String
  public let status: PurchaseLedgerStatus
  public let isActive: Bool
  public let grantedAt: Date?
  public let expiresAt: Date?

  public init(
    productID: String,
    status: PurchaseLedgerStatus = .granted,
    isActive: Bool,
    grantedAt: Date? = nil,
    expiresAt: Date? = nil
  ) {
    self.productID = productID
    self.status = status
    self.isActive = isActive
    self.grantedAt = grantedAt
    self.expiresAt = expiresAt
  }
}

public enum PurchaseResult: Equatable {
  case completed(PurchaseEntitlement)
  case pending
  case cancelled
}

public enum PurchaseAvailability: Equatable {
  case available
  case previewDisabled(reason: String)
  case storeKitNotConfigured(reason: String)

  public var failureReason: String? {
    switch self {
    case .available:
      return nil
    case .previewDisabled(let reason), .storeKitNotConfigured(let reason):
      return reason
    }
  }
}

public struct PurchaseServiceConfiguration: Equatable {
  public let mode: String
  public let isPurchaseCompletionEnabled: Bool
  public let isRestoreEnabled: Bool
  public let hasSeededEntitlements: Bool

  public init(
    mode: String,
    isPurchaseCompletionEnabled: Bool,
    isRestoreEnabled: Bool,
    hasSeededEntitlements: Bool
  ) {
    self.mode = mode
    self.isPurchaseCompletionEnabled = isPurchaseCompletionEnabled
    self.isRestoreEnabled = isRestoreEnabled
    self.hasSeededEntitlements = hasSeededEntitlements
  }

  public var isLaunchSafePreview: Bool {
    mode == "preview"
      && isPurchaseCompletionEnabled == false
      && isRestoreEnabled == false
      && hasSeededEntitlements == false
  }
}

public enum PurchaseServiceError: Error, Equatable {
  case productUnavailable(String)
  case purchaseUnavailable
  case restoreUnavailable
  case verificationFailed
}

extension PurchaseServiceError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .productUnavailable:
      return "상품 정보를 불러오지 못했어요."
    case .purchaseUnavailable:
      return "결제 기능은 아직 준비 중이에요."
    case .restoreUnavailable:
      return "구매 복원을 사용할 수 없어요."
    case .verificationFailed:
      return "구매 검증에 실패했어요."
    }
  }
}

public protocol PurchaseService {
  var configuration: PurchaseServiceConfiguration { get }

  func loadProducts(for offers: [MonetizationOffer]) async -> [PurchaseProduct]
  func purchaseAvailability(for offer: MonetizationOffer) async -> PurchaseAvailability
  func purchase(_ offer: MonetizationOffer) async throws -> PurchaseResult
  func restorePurchases() async throws -> [PurchaseEntitlement]
  func entitlement(for offer: MonetizationOffer) async -> PurchaseEntitlement?
}

public final class PreviewPurchaseService: PurchaseService {
  private let analytics: ProductAnalytics
  private let allowsPurchases: Bool
  private let allowsRestore: Bool
  private var entitlements: [String: PurchaseEntitlement]

  public init(
    analytics: ProductAnalytics = ConsoleProductAnalytics(),
    allowsPurchases: Bool = false,
    allowsRestore: Bool = false,
    entitlements: [String: PurchaseEntitlement] = [:]
  ) {
    self.analytics = analytics
    self.allowsPurchases = allowsPurchases
    self.allowsRestore = allowsRestore
    self.entitlements = entitlements
  }

  public var configuration: PurchaseServiceConfiguration {
    PurchaseServiceConfiguration(
      mode: "preview",
      isPurchaseCompletionEnabled: allowsPurchases,
      isRestoreEnabled: allowsRestore,
      hasSeededEntitlements: entitlements.isEmpty == false
    )
  }

  public func loadProducts(for offers: [MonetizationOffer]) async -> [PurchaseProduct] {
    offers.map(product(for:))
  }

  public func purchaseAvailability(for offer: MonetizationOffer) async -> PurchaseAvailability {
    allowsPurchases
      ? .available
      : .previewDisabled(reason: "preview_purchase_disabled")
  }

  public func purchase(_ offer: MonetizationOffer) async throws -> PurchaseResult {
    analytics.track(.purchaseStarted(offer))

    guard allowsPurchases else {
      analytics.track(.purchaseFailed(offer, reason: "preview_purchase_disabled"))
      throw PurchaseServiceError.purchaseUnavailable
    }

    let entitlement = PurchaseEntitlement(
      productID: offer.productID,
      isActive: true,
      grantedAt: Date(),
      expiresAt: nil
    )
    entitlements[offer.productID] = entitlement
    analytics.track(.purchaseCompleted(offer))

    return .completed(entitlement)
  }

  public func restorePurchases() async throws -> [PurchaseEntitlement] {
    analytics.track(.restorePurchaseStarted())

    guard allowsRestore else {
      analytics.track(.restorePurchaseFailed(reason: "preview_restore_disabled"))
      throw PurchaseServiceError.restoreUnavailable
    }

    let restored = Array(entitlements.values)
    analytics.track(.restorePurchaseCompleted(restoredCount: restored.count))
    return restored
  }

  public func entitlement(for offer: MonetizationOffer) async -> PurchaseEntitlement? {
    entitlements[offer.productID]
  }

  private func product(for offer: MonetizationOffer) -> PurchaseProduct {
    switch offer.productID {
    case MonetizationCatalog.extraDailyBatch.productID:
      return PurchaseProduct(
        offer: offer,
        displayName: "오늘의 무디 더 보기",
        description: "현재 주제에서 새로운 무디를 한 번 더 확인해요.",
        priceText: "준비 중"
      )
    case MonetizationCatalog.priorityLike.productID:
      return PurchaseProduct(
        offer: offer,
        displayName: "우선 좋아요",
        description: "내 좋아요를 더 눈에 띄게 전달해요.",
        priceText: "준비 중"
      )
    case MonetizationCatalog.seeIncomingLikes.productID:
      return PurchaseProduct(
        offer: offer,
        displayName: "나를 좋아한 무디 보기",
        description: "대화를 기다리는 무디를 더 쉽게 확인해요.",
        priceText: "준비 중"
      )
    default:
      return PurchaseProduct(
        offer: offer,
        displayName: offer.productID,
        description: "Falling 유료 기능",
        priceText: "준비 중"
      )
    }
  }
}
