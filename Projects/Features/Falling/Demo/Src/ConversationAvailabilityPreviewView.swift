import DSKit
import SwiftUI

struct ConversationAvailabilityPreviewView: SwiftUI.View {
  private enum Duration: String, CaseIterable, Identifiable {
    case minutes30
    case hour1
    case hours2

    var id: String { rawValue }

    var title: String {
      switch self {
      case .minutes30: return "30분"
      case .hour1: return "1시간"
      case .hours2: return "2시간"
      }
    }

    var detail: String {
      switch self {
      case .minutes30: return "짧게 대화할 여유가 있을 때"
      case .hour1: return "조금 천천히 알아가고 싶을 때"
      case .hours2: return "오늘 충분한 여유가 있을 때"
      }
    }
  }

  private enum AvailabilityState {
    case inactive
    case active
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var state: AvailabilityState
  @State private var selectedDuration: Duration?
  @State private var confirmedDuration: Duration?
  @State private var notice: String?
  @State private var errorMessage: String?
  @State private var isReplacing: Bool

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let active = ["active", "reloaded", "replacing", "clear-error"].contains(step)
    let duration: Duration? = active ? (step == "replacing" ? .hours2 : .hour1) : nil
    _state = SwiftUI.State(initialValue: active ? .active : .inactive)
    _selectedDuration = SwiftUI.State(initialValue: step == "selected" || step == "error" ? .hour1 : duration)
    _confirmedDuration = SwiftUI.State(initialValue: duration)
    _notice = SwiftUI.State(
      initialValue: step == "reloaded"
        ? "서버 시각 기준 합성 상태를 다시 불러왔어요."
        : step == "expired"
          ? "선택한 시간이 지나 자동으로 꺼졌어요."
          : step == "cleared" ? "대화 가능 상태를 일찍 껐어요." : nil
    )
    _errorMessage = SwiftUI.State(
      initialValue: step == "error"
        ? "켜지 못했어요. 선택한 시간은 그대로 두었어요."
        : step == "clear-error" ? "끄지 못했어요. 기존 만료 시간은 그대로예요." : nil
    )
    _isReplacing = SwiftUI.State(initialValue: step == "replacing")
  }

  var body: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
          Text("")
            .frame(height: 0)
            .id("availability-top")

          header

          switch state {
          case .inactive:
            inactiveContent
          case .active:
            activeContent
          }

          footerBoundary
            .padding(.top, 20)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("availability-top", anchor: .top)
        }
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var header: some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 6) {
          brand
          statusPill
        }
      } else {
        HStack {
          brand
          Spacer()
          statusPill
        }
      }
    }
    .frame(minHeight: 48)
  }

  private var brand: some SwiftUI.View {
    Text("CONVERSATION AVAILABILITY")
      .font(.caption.bold())
      .foregroundStyle(accent)
  }

  private var statusPill: some SwiftUI.View {
    Label(state == .active ? "활성" : "비활성", systemImage: state == .active ? "timer" : "moon.zzz")
      .font(.caption.weight(.semibold))
      .foregroundStyle(state == .active ? accent : secondaryText)
      .padding(.horizontal, 10)
      .padding(.vertical, 7)
      .background(state == .active ? accent.opacity(0.12) : surface)
      .clipShape(RoundedRectangle(cornerRadius: 4))
      .fixedSize(horizontal: false, vertical: true)
  }

  private var inactiveContent: some SwiftUI.View {
    Group {
      Text("지금 대화할 여유를\n잠시 알려둘까요?")
        .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 22)

      Text("원할 때 직접 켜고, 선택한 시간이 지나면 자동으로 꺼져요. 온라인이나 최근 접속 상태를 뜻하지 않아요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)

      privacyCard
        .padding(.top, 18)

      if let notice {
        noticeBanner(notice)
          .padding(.top, 12)
      }

      if let errorMessage {
        errorBanner(errorMessage)
          .padding(.top, 12)
      }

      VStack(alignment: .leading, spacing: 10) {
        Text("얼마나 켜둘까요?")
          .font(.headline)
          .foregroundStyle(primaryText)

        ForEach(Duration.allCases) { duration in
          durationRow(duration)
        }
      }
      .padding(.top, 28)

      Button(errorMessage == nil ? "잠시 켜기" : "다시 시도") {
        errorMessage = nil
        notice = nil
        confirmedDuration = selectedDuration
        state = .active
      }
      .buttonStyle(AvailabilityPrimaryButtonStyle(accent: accent, foreground: background))
      .disabled(selectedDuration == nil)
      .opacity(selectedDuration == nil ? 0.38 : 1)
      .padding(.top, 24)

      Button("나중에") {
        selectedDuration = nil
        notice = "아무 상태도 만들지 않았어요."
      }
      .font(.headline)
      .foregroundStyle(primaryText)
      .frame(maxWidth: .infinity, minHeight: 50)
      .padding(.top, 5)
    }
  }

  private var activeContent: some SwiftUI.View {
    Group {
      Text("대화할 여유를\n잠시 표시해 뒀어요.")
        .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 22)

      Text("이 상태는 나에게만 보이며, 합성 미리보기에서는 추천이나 알림에 사용되지 않아요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)

      if let notice {
        noticeBanner(notice)
          .padding(.top, 14)
      }

      if let errorMessage {
        errorBanner(errorMessage)
          .padding(.top, 14)
      }

      activeCard
        .padding(.top, 22)

      Text("시간 바꾸기")
        .font(.headline)
        .foregroundStyle(primaryText)
        .padding(.top, 26)

      VStack(spacing: 8) {
        ForEach(Duration.allCases) { duration in
          durationRow(duration)
        }
      }
      .padding(.top, 10)
      .disabled(isReplacing)
      .opacity(isReplacing ? 0.5 : 1)

      Button(isReplacing ? "변경 중" : "선택한 시간으로 변경") {
        confirmedDuration = selectedDuration
        notice = "합성 만료 시간을 다시 계산했어요."
        errorMessage = nil
        isReplacing = false
      }
      .buttonStyle(AvailabilityPrimaryButtonStyle(accent: accent, foreground: background))
      .disabled(isReplacing || selectedDuration == confirmedDuration)
      .opacity(isReplacing || selectedDuration == confirmedDuration ? 0.38 : 1)
      .padding(.top, 18)

      Button(errorMessage == nil ? "지금 끄기" : "끄기 다시 시도") {
        selectedDuration = nil
        confirmedDuration = nil
        errorMessage = nil
        notice = "대화 가능 상태를 일찍 껐어요."
        state = .inactive
      }
      .font(.headline)
      .foregroundStyle(Color.red.opacity(0.84))
      .frame(maxWidth: .infinity, minHeight: 50)
      .padding(.top, 6)
    }
  }

  private var activeCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      Label("서버 시각 기준", systemImage: "clock.badge.checkmark")
        .font(.headline)
        .foregroundStyle(primaryText)

      Text("남은 시간")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .padding(.top, 18)

      Text(remainingTime)
        .font(.largeTitle.bold())
        .foregroundStyle(accent)
        .padding(.top, 4)

      Divider()
        .overlay(elevatedSurface)
        .padding(.vertical, 18)

      activeMetadata(title: "선택", value: confirmedDuration?.title ?? "없음")
      activeMetadata(title: "자동 종료", value: expiryCopy)
        .padding(.top, 12)

      Text("임의의 종료 시각을 보내지 않고, 선택한 기간으로 합성 서버가 계산한 값이에요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 18)
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func activeMetadata(title: String, value: String) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 4) {
          Text(title).foregroundStyle(secondaryText)
          Text(value).foregroundStyle(primaryText).fontWeight(.semibold)
        }
      } else {
        HStack {
          Text(title).foregroundStyle(secondaryText)
          Spacer()
          Text(value).foregroundStyle(primaryText).fontWeight(.semibold)
        }
      }
    }
    .font(.body)
    .fixedSize(horizontal: false, vertical: true)
  }

  private func durationRow(_ duration: Duration) -> some SwiftUI.View {
    let selected = selectedDuration == duration
    return Button {
      selectedDuration = duration
    } label: {
      HStack(spacing: 13) {
        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(selected ? accent : secondaryText)
        VStack(alignment: .leading, spacing: 3) {
          Text(duration.title)
            .font(.body)
            .foregroundStyle(primaryText)
          Text(duration.detail)
            .font(.footnote)
            .foregroundStyle(secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
      }
      .padding(14)
      .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
  }

  private var privacyCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 9) {
      Label("나에게만 보이는 선택", systemImage: "lock.shield")
        .font(.headline)
        .foregroundStyle(primaryText)
      Text("접속·기기·소켓·마지막 활동을 읽지 않고, 상대에게 공개하거나 알림을 보내지 않아요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func noticeBanner(_ text: String) -> some SwiftUI.View {
    Label(text, systemImage: "checkmark.circle")
      .font(.footnote.weight(.semibold))
      .foregroundStyle(accent)
      .fixedSize(horizontal: false, vertical: true)
      .padding(14)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(accent.opacity(0.10))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func errorBanner(_ text: String) -> some SwiftUI.View {
    Label(text, systemImage: "exclamationmark.circle")
      .font(.footnote.weight(.semibold))
      .foregroundStyle(Color.red.opacity(0.84))
      .fixedSize(horizontal: false, vertical: true)
      .padding(14)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(Color.red.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private var footerBoundary: some SwiftUI.View {
    Label(
      "합성 미리보기 · 공개 상태, 추천 반영, 알림, 위치 추적 없음",
      systemImage: "eye.slash"
    )
    .font(.footnote)
    .foregroundStyle(secondaryText)
    .fixedSize(horizontal: false, vertical: true)
  }

  private var remainingTime: String {
    switch confirmedDuration {
    case .minutes30: return "24분 남음"
    case .hour1: return "52분 남음"
    case .hours2: return "1시간 48분 남음"
    case nil: return ""
    }
  }

  private var expiryCopy: String {
    switch confirmedDuration {
    case .minutes30: return "오후 8:30"
    case .hour1: return "오후 9:00"
    case .hours2: return "오후 10:00"
    case nil: return "없음"
    }
  }
}

private struct AvailabilityPrimaryButtonStyle: SwiftUI.ButtonStyle {
  let accent: Color
  let foreground: Color

  func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some SwiftUI.View {
    configuration.label
      .font(.headline)
      .foregroundStyle(foreground)
      .frame(maxWidth: .infinity, minHeight: 56)
      .background(accent.opacity(configuration.isPressed ? 0.78 : 1))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }
}
