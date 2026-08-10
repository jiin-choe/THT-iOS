import DSKit
import SwiftUI

struct EventDiscoveryPreviewView: SwiftUI.View {
  private enum LoadState {
    case content
    case empty
    case error
  }

  private enum ParticipationState {
    case notJoined
    case joined
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var loadState: LoadState
  @State private var participationState: ParticipationState
  @State private var participantCount: Int
  @State private var isFull: Bool
  @State private var isUpdating: Bool
  @State private var showsUpdateError: Bool

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let joined = step == "joined"
    _loadState = State(
      initialValue: step == "empty" ? .empty : step == "error" ? .error : .content
    )
    _participationState = State(initialValue: joined ? .joined : .notJoined)
    _participantCount = State(initialValue: joined ? 19 : step == "full" ? 24 : 18)
    _isFull = State(initialValue: step == "full")
    _isUpdating = State(initialValue: step == "updating")
    _showsUpdateError = State(initialValue: step == "update-error")
  }

  var body: some SwiftUI.View {
    Group {
      switch loadState {
      case .content:
        eventContent
      case .empty:
        eventStatusView(
          image: DSKitAsset.Bx.noMudy.swiftUIImage,
          title: "예정된 이벤트가 없어요.",
          body: "새 일정이 확정되면 이 화면에서 시간과 참여 조건을 확인할 수 있어요.",
          buttonTitle: "다시 확인"
        ) {
          loadState = .content
        }
      case .error:
        eventStatusView(
          image: DSKitAsset.Bx.transferError.swiftUIImage,
          title: "이벤트를 불러오지 못했어요.",
          body: "연결이 안정되면 같은 화면에서 다시 확인할 수 있어요.",
          buttonTitle: "다시 시도"
        ) {
          loadState = .content
        }
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var eventContent: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader

        Text("이번 주, 같은 주제로\n천천히 이야기해요.")
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 26)

        Text("참여는 선택이며 이벤트를 여는 것만으로 신청되지 않아요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        DSKitAsset.Bx.eventWin.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(
            height: dynamicTypeSize.isAccessibilitySize
              ? 110
              : participationState == .joined ? 145 : 190
          )
          .accessibilityHidden(true)
          .padding(.top, 16)

        if showsUpdateError {
          Label(
            "참여 상태를 바꾸지 못했어요. 기존 상태는 그대로 유지했어요.",
            systemImage: "exclamationmark.circle"
          )
          .font(.footnote.weight(.semibold))
          .foregroundStyle(Color.red.opacity(0.82))
          .fixedSize(horizontal: false, vertical: true)
          .padding(14)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(Color.red.opacity(0.08))
          .clipShape(RoundedRectangle(cornerRadius: 8))
          .padding(.top, 12)
        }

        eventCard
          .padding(.top, 18)

        Label(
          "참가자 목록과 정확한 장소는 공개하지 않아요.",
          systemImage: "lock.shield"
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 18)

        Text("이벤트 참여와 마케팅 알림 동의는 서로 별개예요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 8)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, dynamicTypeSize.isAccessibilitySize ? 250 : 150)
    }
    .safeAreaInset(edge: .bottom) {
      eventActions
    }
  }

  private var eventCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 12) {
            eventTitle
            statusPill
          }
        } else {
          HStack(alignment: .top, spacing: 12) {
            eventTitle
            Spacer(minLength: 8)
            statusPill
          }
        }
      }

      Divider()
        .overlay(Color(asset: DSKitAsset.Color.neutral500))
        .padding(.vertical, 18)

      VStack(alignment: .leading, spacing: 13) {
        metadataRow(
          symbol: "calendar",
          title: "시간",
          value: "8월 15일 토요일 · 오후 7:00–8:00"
        )
        metadataRow(
          symbol: "location",
          title: "범위",
          value: "서울 전체 · 온라인 대화"
        )
        metadataRow(
          symbol: "person.2",
          title: "참여",
          value: "\(participantCount) / 24명"
        )
      }

      Text(nextStepCopy)
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 18)

    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .contain)
  }

  private var statusPill: some SwiftUI.View {
    Text(statusTitle)
      .font(.caption.weight(.semibold))
      .foregroundStyle(isFull ? secondaryText : accent)
      .padding(.horizontal, 9)
      .padding(.vertical, 6)
      .background(isFull ? background : accent.opacity(0.14))
      .clipShape(RoundedRectangle(cornerRadius: 4))
      .fixedSize()
  }

  private var eventTitle: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 5) {
      Text("주말 가치관 대화")
        .font(.title3.bold())
        .foregroundStyle(primaryText)
      Text("처음 만난 사람과 오래 이야기하게 되는 순간")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(accent)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  @ViewBuilder
  private var eventActions: some SwiftUI.View {
    VStack(spacing: 8) {
      if participationState == .joined {
        Label("대화 입장은 시작 시간에 열려요", systemImage: "clock")
          .font(.headline)
          .foregroundStyle(secondaryText)
          .frame(maxWidth: .infinity, minHeight: 56)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))

        Button("참여 취소") {
          cancelParticipation()
        }
        .font(.headline)
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 48)
        .disabled(isUpdating)
      } else {
        Button(isUpdating ? "처리 중" : isFull ? "마감되었어요" : "참여하기") {
          joinEvent()
        }
        .buttonStyle(EventPrimaryButtonStyle(accent: accent, foreground: background))
        .disabled(isUpdating || isFull)
        .opacity(isFull ? 0.42 : 1)
      }

      Text("합성 미리보기 · 서버에 저장하지 않음")
        .font(.caption)
        .foregroundStyle(secondaryText)
    }
    .padding(.horizontal, 20)
    .padding(.top, 10)
    .padding(.bottom, 12)
    .background(background)
  }

  private var statusTitle: String {
    if participationState == .joined {
      return "참여 완료"
    }
    return isFull ? "마감" : "신청 가능"
  }

  private var nextStepCopy: String {
    if participationState == .joined {
      return "시작 시간이 되면 이 화면에서 입장 상태를 확인할 수 있어요."
    }
    if isFull {
      return "현재 정원이 모두 찼어요. 대기 신청은 운영 정책이 정해진 뒤 제공됩니다."
    }
    return "참여 후에도 시작 전까지 취소할 수 있어요."
  }

  private var brandHeader: some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 6) {
          brandText
          Text("EVENT")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(accent)
        }
      } else {
        HStack {
          brandText
          Spacer()
          Text("EVENT")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(accent)
        }
      }
    }
    .frame(minHeight: 48)
  }

  private var brandText: some SwiftUI.View {
    Text("FALLING")
      .font(.caption.bold())
      .foregroundStyle(accent)
  }

  private func metadataRow(
    symbol: String,
    title: String,
    value: String
  ) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 6) {
          Label(title, systemImage: symbol)
            .font(.subheadline)
            .foregroundStyle(accent)
          Text(value)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(primaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
      } else {
        HStack(alignment: .top, spacing: 12) {
          Image(systemName: symbol)
            .font(.body.weight(.semibold))
            .foregroundStyle(accent)
            .frame(width: 24)

          Text(title)
            .font(.subheadline)
            .foregroundStyle(secondaryText)
            .frame(width: 44, alignment: .leading)

          Text(value)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(primaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
    .accessibilityElement(children: .combine)
  }

  private func eventStatusView(
    image: SwiftUI.Image,
    title: String,
    body: String,
    buttonTitle: String,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader

        image
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 180 : 240)
          .accessibilityHidden(true)
          .padding(.top, dynamicTypeSize.isAccessibilitySize ? 18 : 34)

        Text(title)
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 28)

        Text(body)
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 120)
    }
    .safeAreaInset(edge: .bottom) {
      Button(buttonTitle, action: action)
        .buttonStyle(EventPrimaryButtonStyle(accent: accent, foreground: background))
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 20)
        .background(background)
    }
  }

  private func joinEvent() {
    guard participationState == .notJoined, !isFull, !isUpdating else { return }
    participationState = .joined
    participantCount = 19
    showsUpdateError = false
  }

  private func cancelParticipation() {
    guard participationState == .joined, !isUpdating else { return }
    participationState = .notJoined
    participantCount = 18
    showsUpdateError = false
  }
}

private struct EventPrimaryButtonStyle: SwiftUI.ButtonStyle {
  let accent: Color
  let foreground: Color

  func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some SwiftUI.View {
    configuration.label
      .font(.headline)
      .foregroundStyle(foreground)
      .frame(maxWidth: .infinity, minHeight: 56)
      .background(accent.opacity(configuration.isPressed ? 0.78 : 1))
      .clipShape(RoundedRectangle(cornerRadius: 8))
      .scaleEffect(configuration.isPressed ? 0.985 : 1)
      .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
  }
}
