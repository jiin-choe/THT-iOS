import Foundation

enum NotificationCenterSection: CaseIterable, Equatable {
  case today
  case earlier
}

enum NotificationCenterCategory: Equatable {
  case match
  case like
  case chat
  case service
}

struct NotificationCenterItem: Equatable, Identifiable {
  let id: String
  let section: NotificationCenterSection
  let category: NotificationCenterCategory
  let title: String
  let body: String
  let relativeTime: String
}

enum NotificationCenterState: Equatable {
  case loading
  case empty
  case error
  case unavailable
  case content([NotificationCenterItem])
}

enum NotificationCenterPolicy {
  static let productionState = NotificationCenterState.unavailable

  static func content(_ items: [NotificationCenterItem]) -> NotificationCenterState {
    items.isEmpty ? .empty : .content(items)
  }
}
