import UIKit

import DSKit

public enum NotificationCenterPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let controller = TFBaseHostingController(rootView: NotificationCenterView(
      state: previewState(step),
      onRetry: {},
      onOpenSettings: {},
      initialScrollToBottom: step.hasSuffix("-scrolled")
    ))
    controller.title = "알림"
    return controller
  }

  private static func previewState(_ step: String) -> NotificationCenterState {
    switch step {
    case "content", "content-scrolled":
      NotificationCenterPolicy.content(previewItems)
    case "empty":
      .empty
    case "loading":
      .loading
    case "error":
      .error
    case "unavailable", "unavailable-scrolled":
      .unavailable
    default:
      .unavailable
    }
  }

  private static let previewItems = [
    NotificationCenterItem(
      id: "demo-match",
      section: .today,
      category: .match,
      title: "미리보기 매치가 도착했어요",
      body: "테스트 매치 알림의 제목과 두 줄 본문을 확인해요.",
      relativeTime: "방금"
    ),
    NotificationCenterItem(
      id: "demo-chat",
      section: .today,
      category: .chat,
      title: "미리보기 대화 알림",
      body: "테스트 대화에서 새로운 메시지가 온 상황이에요.",
      relativeTime: "2시간 전"
    ),
    NotificationCenterItem(
      id: "demo-like",
      section: .earlier,
      category: .like,
      title: "미리보기 좋아요 알림",
      body: "실제 회원 정보 없이 목록 밀도와 긴 문장을 확인해요.",
      relativeTime: "어제"
    ),
    NotificationCenterItem(
      id: "demo-service",
      section: .earlier,
      category: .service,
      title: "미리보기 서비스 안내",
      body: "이 항목은 저장하거나 읽음 상태를 만들지 않는 테스트 데이터예요.",
      relativeTime: "3일 전"
    )
  ]
}
