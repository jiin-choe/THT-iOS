import SwiftUI
import UIKit

import DSKit

struct NotificationCenterView: SwiftUI.View {
  let state: NotificationCenterState
  let onRetry: () -> Void
  let onOpenSettings: () -> Void
  let initialScrollToBottom: Bool

  init(
    state: NotificationCenterState,
    onRetry: @escaping () -> Void,
    onOpenSettings: @escaping () -> Void,
    initialScrollToBottom: Bool = false
  ) {
    self.state = state
    self.onRetry = onRetry
    self.onOpenSettings = onOpenSettings
    self.initialScrollToBottom = initialScrollToBottom
  }

  var body: some SwiftUI.View {
    Group {
      switch state {
      case .loading:
        message(
          symbol: nil,
          title: "알림을 확인하고 있어요",
          body: nil,
          isLoading: true,
          actionTitle: nil,
          action: {}
        )
      case .empty:
        message(
          symbol: "bell",
          title: "아직 새로운 알림이 없어요",
          body: "새 소식이 생기면 이곳에서 확인할 수 있어요.",
          isLoading: false,
          actionTitle: "마이에서 설정 관리",
          action: onOpenSettings
        )
      case .error:
        message(
          symbol: "exclamationmark.circle",
          title: "알림을 불러오지 못했어요",
          body: "잠시 후 다시 시도해 주세요.",
          isLoading: false,
          actionTitle: "다시 시도",
          action: onRetry
        )
      case .unavailable:
        message(
          symbol: "bell",
          title: "알림 내역 준비 중",
          body: "지금은 알림 내역을 제공하지 않아요. 알림 수신 여부는 마이의 설정에서 관리할 수 있어요.",
          isLoading: false,
          actionTitle: "마이에서 설정 관리",
          action: onOpenSettings
        )
      case .content(let items):
        content(items)
      }
    }
    .background(background.ignoresSafeArea())
  }

  private func message(
    symbol: String?,
    title: String,
    body: String?,
    isLoading: Bool,
    actionTitle: String?,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    GeometryReader { geometry in
      ScrollViewReader { proxy in
        ScrollView {
          VStack(spacing: 0) {
            if isLoading {
              ProgressView()
                .tint(yellow)
                .controlSize(.large)
            } else if let symbol {
              Image(systemName: symbol)
                .font(.system(size: 44, weight: .regular))
                .foregroundStyle(primary)
                .accessibilityHidden(true)
            }

            Text(title)
              .font(.title3.weight(.semibold))
              .foregroundStyle(primary)
              .multilineTextAlignment(.center)
              .padding(.top, 20)

            if let body {
              Text(body)
                .font(.body)
                .foregroundStyle(secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            }

            if let actionTitle {
              Button(action: action) {
                Text(actionTitle)
                  .font(.body.weight(.semibold))
                  .frame(maxWidth: .infinity, minHeight: 52)
              }
              .buttonStyle(.plain)
              .foregroundStyle(background)
              .background(yellow)
              .clipShape(RoundedRectangle(cornerRadius: 8))
              .padding(.top, 28)
              .accessibilityHint("마이 탭의 설정 관리 화면으로 이동합니다")
            }
          }
          .frame(maxWidth: 520)
          .padding(.horizontal, 28)
          .padding(.vertical, 24)
          .frame(minHeight: geometry.size.height)
          .frame(maxWidth: .infinity)
          .id("notification-message-content")
        }
        .scrollBounceBehavior(.basedOnSize)
        .onAppear {
          guard initialScrollToBottom else { return }
          DispatchQueue.main.async {
            proxy.scrollTo("notification-message-content", anchor: .bottom)
          }
        }
      }
    }
  }

  private func content(_ items: [NotificationCenterItem]) -> some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView {
        LazyVStack(spacing: 0) {
          ForEach(NotificationCenterSection.allCases, id: \.self) { section in
            let sectionItems = items.filter { $0.section == section }
            if sectionItems.isEmpty == false {
              sectionHeader(section)
              ForEach(sectionItems) { item in
                row(item)
                  .id(item.id)
                Divider()
                  .overlay(divider)
                  .padding(.horizontal, 20)
              }
            }
          }
        }
        .padding(.bottom, 24)
      }
      .onAppear {
        guard initialScrollToBottom, let lastID = items.last?.id else { return }
        DispatchQueue.main.async {
          proxy.scrollTo(lastID, anchor: .bottom)
        }
      }
    }
  }

  private func sectionHeader(_ section: NotificationCenterSection) -> some SwiftUI.View {
    Text(section == .today ? "오늘" : "이전 알림")
      .font(.headline.weight(.semibold))
      .foregroundStyle(primary)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, 20)
      .padding(.top, 20)
      .padding(.bottom, 8)
  }

  private func row(_ item: NotificationCenterItem) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 7) {
      Text(categoryLabel(item.category))
        .font(.caption.weight(.semibold))
        .foregroundStyle(categoryColor(item.category))

      ViewThatFits(in: .horizontal) {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
          Text(item.title)
            .font(.headline.weight(.semibold))
            .foregroundStyle(primary)
            .frame(maxWidth: .infinity, alignment: .leading)
          time(item.relativeTime)
        }

        VStack(alignment: .leading, spacing: 4) {
          Text(item.title)
            .font(.headline.weight(.semibold))
            .foregroundStyle(primary)
          time(item.relativeTime)
        }
      }

      Text(item.body)
        .font(.body)
        .foregroundStyle(secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, 20)
    .padding(.vertical, 16)
    .accessibilityElement(children: .combine)
  }

  private func time(_ text: String) -> some SwiftUI.View {
    Text(text)
      .font(.caption)
      .foregroundStyle(secondary)
  }

  private func categoryLabel(_ category: NotificationCenterCategory) -> String {
    switch category {
    case .match: "매치"
    case .like: "좋아요"
    case .chat: "대화"
    case .service: "서비스"
    }
  }

  private func categoryColor(_ category: NotificationCenterCategory) -> Color {
    switch category {
    case .match: yellow
    case .like: Color(red: 1, green: 0.42, blue: 0.42)
    case .chat: Color(red: 0.31, green: 0.82, blue: 0.77)
    case .service: Color(uiColor: DSKitAsset.Color.neutral300.color)
    }
  }

  private var background: Color {
    Color(uiColor: DSKitAsset.Color.neutral700.color)
  }

  private var primary: Color {
    Color(uiColor: DSKitAsset.Color.neutral50.color)
  }

  private var secondary: Color {
    Color(uiColor: DSKitAsset.Color.neutral400.color)
  }

  private var divider: Color {
    Color(uiColor: DSKitAsset.Color.neutral600.color)
  }

  private var yellow: Color {
    Color(uiColor: DSKitAsset.Color.primary500.color)
  }
}
