//
//  ProductAnalytics.swift
//  Core
//
//  Created by Codex on 2026/08/01.
//

import Foundation

public protocol ProductAnalytics {
  func track(_ event: ProductAnalyticsEvent)
}

public struct ProductAnalyticsEvent {
  public let name: String
  public let parameters: [String: String]

  public init(name: String, parameters: [String: String] = [:]) {
    self.name = name
    self.parameters = parameters
  }
}

public extension ProductAnalyticsEvent {
  static func signupStepViewed(_ step: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "signup_step_viewed", parameters: ["step": step])
  }

  static func signupStepCompleted(_ step: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "signup_step_completed", parameters: ["step": step])
  }

  static func signupStepError(step: String, reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "signup_step_error",
      parameters: [
        "step": step,
        "reason": reason
      ]
    )
  }

  static func signupResumed(_ step: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "signup_resumed", parameters: ["step": step])
  }

  static func permissionPromptViewed(permission: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "permission_prompt_viewed",
      parameters: [
        "permission": permission,
        "source": source
      ]
    )
  }

  static func permissionResult(permission: String, result: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "permission_result",
      parameters: [
        "permission": permission,
        "result": result,
        "source": source
      ]
    )
  }

  static func fallingSessionStarted() -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "falling_session_started")
  }

  static func topicSelected(topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "topic_selected", parameters: ["topic_id": topicID])
  }

  static func profileCardViewed(userID: String, topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_card_viewed",
      parameters: [
        "user_id": userID,
        "topic_id": topicID
      ]
    )
  }

  static func profileLiked(userID: String, topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_liked",
      parameters: [
        "user_id": userID,
        "topic_id": topicID
      ]
    )
  }

  static func profileRejected(userID: String, topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_rejected",
      parameters: [
        "user_id": userID,
        "topic_id": topicID
      ]
    )
  }

  static func profileReported(userID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_reported",
      parameters: [
        "user_id": userID,
        "source": source
      ]
    )
  }

  static func safetyCenterViewed(source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "safety_center_viewed",
      parameters: [
        "source": source
      ]
    )
  }

  static func contactBlockSettingViewed(blockedCount: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "contact_block_setting_viewed",
      parameters: [
        "blocked_count": String(blockedCount)
      ]
    )
  }

  static func contactBlockUpdated(blockedCount: Int, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "contact_block_updated",
      parameters: [
        "blocked_count": String(blockedCount),
        "source": source
      ]
    )
  }

  static func contactBlockUpdateFailed(reason: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "contact_block_update_failed",
      parameters: [
        "reason": reason,
        "source": source
      ]
    )
  }

  static func supportInquiryViewed(source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "support_inquiry_viewed",
      parameters: [
        "source": source
      ]
    )
  }

  static func supportInquirySubmitted(source: String, contentLength: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "support_inquiry_submitted",
      parameters: [
        "source": source,
        "content_length": String(contentLength)
      ]
    )
  }

  static func supportInquiryCompleted(source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "support_inquiry_completed",
      parameters: [
        "source": source
      ]
    )
  }

  static func supportInquiryFailed(source: String, reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "support_inquiry_failed",
      parameters: [
        "source": source,
        "reason": reason
      ]
    )
  }

  static func accountDeletionViewed(step: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_viewed",
      parameters: [
        "step": step
      ]
    )
  }

  static func accountDeletionReasonSelected(reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_reason_selected",
      parameters: [
        "reason": reason
      ]
    )
  }

  static func accountDeletionValidationFailed(reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_validation_failed",
      parameters: [
        "reason": reason
      ]
    )
  }

  static func accountDeletionSubmitted(
    reason: String,
    detailReason: String,
    feedbackLength: Int
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_submitted",
      parameters: [
        "reason": reason,
        "detail_reason": detailReason,
        "feedback_length": String(feedbackLength)
      ]
    )
  }

  static func accountDeletionCompleted(reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_completed",
      parameters: [
        "reason": reason
      ]
    )
  }

  static func accountDeletionFailed(reason: String, errorReason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "account_deletion_failed",
      parameters: [
        "reason": reason,
        "error_reason": errorReason
      ]
    )
  }

  static func profileCardTimerPaused(userID: String, topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_card_timer_paused",
      parameters: [
        "user_id": userID,
        "topic_id": topicID
      ]
    )
  }

  static func profileCardTimerResumed(userID: String, topicID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "profile_card_timer_resumed",
      parameters: [
        "user_id": userID,
        "topic_id": topicID
      ]
    )
  }

  static func matchCreated(chatRoomID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "match_created",
      parameters: [
        "chat_room_id": chatRoomID,
        "source": source
      ]
    )
  }

  static func likeTabOpened(source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "like_tab_opened",
      parameters: [
        "source": source
      ]
    )
  }

  static func incomingLikeListLoaded(totalCount: Int, isEmpty: Bool) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "incoming_like_list_loaded",
      parameters: [
        "total_count": String(totalCount),
        "is_empty": String(isEmpty)
      ]
    )
  }

  static func incomingLikeOpened(userID: String, topicID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "incoming_like_opened",
      parameters: [
        "user_id": userID,
        "topic_id": topicID,
        "source": source
      ]
    )
  }

  static func incomingLikeAccepted(userID: String, topicID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "incoming_like_accepted",
      parameters: [
        "user_id": userID,
        "topic_id": topicID,
        "source": source
      ]
    )
  }

  static func incomingLikeRejected(userID: String, topicID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "incoming_like_rejected",
      parameters: [
        "user_id": userID,
        "topic_id": topicID,
        "source": source
      ]
    )
  }

  static func chatRoomOpened(chatRoomID: String, source: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "chat_room_opened",
      parameters: [
        "chat_room_id": chatRoomID,
        "source": source
      ]
    )
  }

  static func chatRoomLoadFailed(chatRoomID: String, source: String, reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "chat_room_load_failed",
      parameters: [
        "chat_room_id": chatRoomID,
        "source": source,
        "reason": reason
      ]
    )
  }

  static func messageSent(chatRoomID: String, messageLength: Int, participantCount: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "message_sent",
      parameters: [
        "chat_room_id": chatRoomID,
        "message_length": String(messageLength),
        "participant_count": String(participantCount)
      ]
    )
  }

  static func messageSendFailed(
    chatRoomID: String,
    reason: String,
    messageLength: Int,
    participantCount: Int
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "message_send_failed",
      parameters: [
        "chat_room_id": chatRoomID,
        "reason": reason,
        "message_length": String(messageLength),
        "participant_count": String(participantCount)
      ]
    )
  }

  static func firstMessageSent(chatRoomID: String, messageLength: Int, participantCount: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "first_message_sent",
      parameters: [
        "chat_room_id": chatRoomID,
        "message_length": String(messageLength),
        "participant_count": String(participantCount)
      ]
    )
  }

  static func paywallViewed(surface: String, productID: String, experimentID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "paywall_viewed",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID
      ]
    )
  }

  static func paywallViewed(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    paywallViewed(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID
    )
  }

  static func monetizationSurfaceViewed(
    surface: String,
    productID: String,
    experimentID: String
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "monetization_surface_viewed",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID
      ]
    )
  }

  static func monetizationSurfaceViewed(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    monetizationSurfaceViewed(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID
    )
  }

  static func monetizationSurfaceTapped(
    surface: String,
    productID: String,
    experimentID: String
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "monetization_surface_tapped",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID
      ]
    )
  }

  static func monetizationSurfaceTapped(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    monetizationSurfaceTapped(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID
    )
  }

  static func purchaseStarted(surface: String, productID: String, experimentID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "purchase_started",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID
      ]
    )
  }

  static func purchaseStarted(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    purchaseStarted(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID
    )
  }

  static func productLoadStarted(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "product_load_started",
      parameters: [
        "surface": offer.surface,
        "product_id": offer.productID,
        "experiment_id": offer.experimentID
      ]
    )
  }

  static func productLoadCompleted(_ offer: MonetizationOffer, productCount: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "product_load_completed",
      parameters: [
        "surface": offer.surface,
        "product_id": offer.productID,
        "experiment_id": offer.experimentID,
        "product_count": String(productCount)
      ]
    )
  }

  static func productLoadFailed(_ offer: MonetizationOffer, reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "product_load_failed",
      parameters: [
        "surface": offer.surface,
        "product_id": offer.productID,
        "experiment_id": offer.experimentID,
        "reason": reason
      ]
    )
  }

  static func purchaseCompleted(surface: String, productID: String, experimentID: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "purchase_completed",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID
      ]
    )
  }

  static func purchaseCompleted(_ offer: MonetizationOffer) -> ProductAnalyticsEvent {
    purchaseCompleted(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID
    )
  }

  static func purchaseFailed(
    surface: String,
    productID: String,
    experimentID: String,
    reason: String
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "purchase_failed",
      parameters: [
        "surface": surface,
        "product_id": productID,
        "experiment_id": experimentID,
        "reason": reason
      ]
    )
  }

  static func purchaseFailed(_ offer: MonetizationOffer, reason: String) -> ProductAnalyticsEvent {
    purchaseFailed(
      surface: offer.surface,
      productID: offer.productID,
      experimentID: offer.experimentID,
      reason: reason
    )
  }

  static func entitlementConsumePrepared(_ request: EntitlementConsumptionRequest) -> ProductAnalyticsEvent {
    var parameters = [
      "entitlement_key": request.entitlementKey.rawValue,
      "product_id": request.productID,
      "surface": request.sourceSurface,
      "experiment_id": request.experimentID
    ]

    if let topicID = request.topicID {
      parameters["topic_id"] = topicID
    }

    if let cursorIndex = request.cursorIndex {
      parameters["cursor_index"] = String(cursorIndex)
    }

    return ProductAnalyticsEvent(
      name: "entitlement_consume_prepared",
      parameters: parameters
    )
  }

  static func entitlementConsumeSucceeded(
    _ result: EntitlementConsumptionResult
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "entitlement_consume_succeeded",
      parameters: [
        "entitlement_key": result.request.entitlementKey.rawValue,
        "product_id": result.request.productID,
        "surface": result.request.sourceSurface,
        "experiment_id": result.request.experimentID,
        "remaining_count": String(result.remainingCount),
        "is_duplicate_request": String(result.isDuplicateRequest)
      ]
    )
  }

  static func entitlementConsumeFailed(
    _ request: EntitlementConsumptionRequest,
    reason: String
  ) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "entitlement_consume_failed",
      parameters: [
        "entitlement_key": request.entitlementKey.rawValue,
        "product_id": request.productID,
        "surface": request.sourceSurface,
        "experiment_id": request.experimentID,
        "reason": reason
      ]
    )
  }

  static func restorePurchaseStarted() -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(name: "restore_purchase_started")
  }

  static func restorePurchaseCompleted(restoredCount: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "restore_purchase_completed",
      parameters: [
        "restored_count": String(restoredCount)
      ]
    )
  }

  static func restorePurchaseFailed(reason: String) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "restore_purchase_failed",
      parameters: [
        "reason": reason
      ]
    )
  }

  static func topicOpenerUsed(chatRoomID: String, hasTopic: Bool, draftLength: Int) -> ProductAnalyticsEvent {
    ProductAnalyticsEvent(
      name: "topic_opener_used",
      parameters: [
        "chat_room_id": chatRoomID,
        "has_topic": String(hasTopic),
        "draft_length": String(draftLength)
      ]
    )
  }
}

public final class ConsoleProductAnalytics: ProductAnalytics {
  public init() { }

  public func track(_ event: ProductAnalyticsEvent) {
    let parameters = event.parameters
      .sorted { $0.key < $1.key }
      .map { "\($0.key)=\(safeConsoleValue(for: $0.key, value: $0.value))" }
      .joined(separator: " ")

    if parameters.isEmpty {
      TFLogger.dataLogger.info("[Analytics] \(event.name)")
    } else {
      TFLogger.dataLogger.info("[Analytics] \(event.name) \(parameters)")
    }
  }

  private func safeConsoleValue(for key: String, value: String) -> String {
    let sensitiveKeys: Set<String> = [
      "chat_room_id",
      "idempotency_key",
      "user_id"
    ]

    guard sensitiveKeys.contains(key) else { return value }
    guard value.isEmpty == false else { return "" }
    return "<redacted>"
  }
}
