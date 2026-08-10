import Core
import DSKit
import SwiftUI

struct PrivateViewNotificationPreviewView: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var isPrivateViewEnabled: Bool

  private let requestedTitle: String
  private let requestedBody: String
  private let policy = PrivateViewNotificationPolicy()

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    _isPrivateViewEnabled = State(initialValue: step == "private")

    switch step {
    case "blank":
      requestedTitle = "   "
      requestedBody = "\n  "
    case "long":
      requestedTitle = "미리보기 상대 A님에게서 아주 길고 자세한 새로운 알림이 도착했습니다"
      requestedBody = "합성 대화의 구체적인 본문이 여러 줄과    불필요한 공백을 포함한 채 도착했지만 표시 전에 안전하게 정리되고 정해진 길이 안에서만 보여요."
    default:
      requestedTitle = "미리보기 상대 A님의 새 메시지"
      requestedBody = "주말에 작은 전시를 함께 보러 갈까요?"
    }
  }

  var body: some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        ScrollViewReader { proxy in
          ScrollView(showsIndicators: false) {
            previewContent
          }
          .onAppear {
            DispatchQueue.main.async {
              proxy.scrollTo("notification-preview-top", anchor: .top)
            }
          }
        }
      } else {
        previewContent
          .frame(maxHeight: .infinity, alignment: .top)
      }
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
  }

  private var previewContent: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 20) {
      SwiftUI.Color(red: 0, green: 0, blue: 0).opacity(0)
        .frame(height: 1)
        .id("notification-preview-top")

      VStack(alignment: .leading, spacing: 8) {
        Text("알림 미리보기")
          .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
        Text("잠금 화면에 표시될 합성 알림을 확인해요.")
          .font(.body)
          .foregroundStyle(secondaryText)
      }

      Picker("알림 공개 범위", selection: $isPrivateViewEnabled) {
        Text("일반").tag(false)
        Text("Private View").tag(true)
      }
      .pickerStyle(.segmented)
      .accessibilityLabel("알림 공개 범위")

      previewSection(
        title: "전달 요청",
        content: PrivateViewNotificationContent(
          title: requestedTitle,
          body: requestedBody
        ),
        symbol: "arrow.down.doc"
      )

      previewSection(
        title: "표시 결과",
        content: displayedContent,
        symbol: isPrivateViewEnabled ? "lock.shield.fill" : "bell.fill"
      )

      Label {
        Text("이 화면은 합성 데이터로 정책 결과만 보여줘요. 알림 권한 요청, 푸시 수신, 딥링크 이동, 서버 연결은 실행하지 않아요.")
          .fixedSize(horizontal: false, vertical: true)
      } icon: {
        Image(systemName: "lock.shield")
      }
      .font(.footnote)
      .foregroundStyle(secondaryText)
      .accessibilityElement(children: .combine)
    }
    .padding(.horizontal, 20)
    .padding(.top, 16)
    .padding(.bottom, 28)
  }

  private var displayedContent: PrivateViewNotificationContent {
    policy.content(
      requestedTitle: requestedTitle,
      requestedBody: requestedBody,
      isPrivateViewEnabled: isPrivateViewEnabled
    )
  }

  private func previewSection(
    title: String,
    content: PrivateViewNotificationContent,
    symbol: String
  ) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Text(title)
        .font(.caption.weight(.semibold))
        .foregroundStyle(secondaryText)

      HStack(alignment: .top, spacing: 13) {
        Image(systemName: symbol)
          .font(.headline)
          .foregroundStyle(accent)
          .frame(width: 32, height: 32)
          .background(elevatedSurface)
          .clipShape(RoundedRectangle(cornerRadius: 6))

        VStack(alignment: .leading, spacing: 5) {
          Text(content.title.isEmpty ? "빈 제목" : content.title)
            .font(.headline)
            .foregroundStyle(primaryText)
            .fixedSize(horizontal: false, vertical: true)
          Text(content.body.isEmpty ? "빈 내용" : content.body)
            .font(.body)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }

        Spacer(minLength: 0)
      }
      .padding(16)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
      .accessibilityElement(children: .combine)
    }
  }
}
