//
//  MonetizationCatalog.swift
//  Core
//
//  Created by Codex on 2026/08/01.
//

import Foundation

public struct MonetizationOffer: Equatable {
  public let surface: String
  public let productID: String
  public let experimentID: String

  public init(surface: String, productID: String, experimentID: String) {
    self.surface = surface
    self.productID = productID
    self.experimentID = experimentID
  }
}

public enum MonetizationCatalog {
  public static let extraDailyBatch = MonetizationOffer(
    surface: "falling_daily_batch_end",
    productID: "falling.extra_daily_batch.1",
    experimentID: "monetization_mvp_v1"
  )

  public static let priorityLike = MonetizationOffer(
    surface: "falling_like_confirmation",
    productID: "falling.priority_like.1",
    experimentID: "monetization_mvp_v1"
  )

  public static let seeIncomingLikes = MonetizationOffer(
    surface: "like_tab_incoming_list",
    productID: "falling.see_incoming_likes.1",
    experimentID: "monetization_mvp_v1"
  )
}
