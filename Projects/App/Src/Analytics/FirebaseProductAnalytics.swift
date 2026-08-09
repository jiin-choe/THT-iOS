//
//  FirebaseProductAnalytics.swift
//  Application
//
//  Created by Codex on 2026/08/01.
//

import CryptoKit
import Foundation

import Core
import FirebaseAnalytics

final class FirebaseProductAnalytics: ProductAnalytics {
  private let fallback: ProductAnalytics?

  init(fallback: ProductAnalytics? = nil) {
    self.fallback = fallback
  }

  func track(_ event: ProductAnalyticsEvent) {
    Analytics.logEvent(event.name, parameters: sanitizedParameters(event.parameters))
    fallback?.track(event)
  }

  private func sanitizedParameters(_ parameters: [String: String]) -> [String: Any] {
    parameters.reduce(into: [String: Any]()) { result, item in
      result[item.key] = shouldHashValue(for: item.key)
      ? sha256(item.value)
      : item.value
    }
  }

  private func shouldHashValue(for key: String) -> Bool {
    key == "user_id" ||
    key == "chat_room_id"
  }

  private func sha256(_ value: String) -> String {
    let digest = SHA256.hash(data: Data(value.utf8))
    return digest.map { String(format: "%02x", $0) }.joined()
  }
}
