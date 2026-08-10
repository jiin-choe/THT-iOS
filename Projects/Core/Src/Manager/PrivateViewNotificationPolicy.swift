import Foundation

public struct PrivateViewNotificationContent: Equatable {
  public let title: String
  public let body: String

  public init(title: String, body: String) {
    self.title = title
    self.body = body
  }
}

public struct PrivateViewNotificationPolicy {
  public static let genericContent = PrivateViewNotificationContent(
    title: "Falling",
    body: "새로운 소식이 있어요."
  )

  public init() {}

  public func content(
    requestedTitle: String?,
    requestedBody: String?,
    isPrivateViewEnabled: Bool
  ) -> PrivateViewNotificationContent {
    guard !isPrivateViewEnabled else {
      return Self.genericContent
    }

    let title = normalized(requestedTitle, maximumCount: 40)
    let body = normalized(requestedBody, maximumCount: 120)

    return PrivateViewNotificationContent(
      title: title.isEmpty ? Self.genericContent.title : title,
      body: body.isEmpty ? Self.genericContent.body : body
    )
  }

  public func requestIdentifier(messageID: String?) -> String {
    let normalizedID = normalized(messageID, maximumCount: 96)
    return normalizedID.isEmpty
      ? "falling.data-message"
      : "falling.data-message.\(normalizedID)"
  }

  private func normalized(
    _ value: String?,
    maximumCount: Int
  ) -> String {
    guard let value else { return "" }
    let compact = value
      .split(whereSeparator: { $0.isWhitespace })
      .joined(separator: " ")
    return String(compact.prefix(maximumCount))
  }
}
