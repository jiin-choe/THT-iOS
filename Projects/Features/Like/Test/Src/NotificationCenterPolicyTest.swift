import XCTest

@testable import Like

final class NotificationCenterPolicyTest: XCTestCase {
  func testProductionFailsClosedWithoutHistoryContract() {
    XCTAssertEqual(NotificationCenterPolicy.productionState, .unavailable)
  }

  func testEmptyItemsRemainAnHonestEmptyState() {
    XCTAssertEqual(NotificationCenterPolicy.content([]), .empty)
  }

  func testContentPreservesInputOrderWithoutReadOrDestinationState() {
    let items = [
      NotificationCenterItem(
        id: "receipt-2",
        section: .today,
        category: .service,
        title: "제목",
        body: "본문",
        relativeTime: "방금"
      ),
      NotificationCenterItem(
        id: "receipt-1",
        section: .earlier,
        category: .chat,
        title: "이전 제목",
        body: "이전 본문",
        relativeTime: "어제"
      )
    ]

    XCTAssertEqual(NotificationCenterPolicy.content(items), .content(items))
    XCTAssertEqual(
      Set(Mirror(reflecting: items[0]).children.compactMap(\.label)),
      ["id", "section", "category", "title", "body", "relativeTime"]
    )
  }
}
