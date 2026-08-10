import DSKit
import SwiftUI

struct ConversationFeedbackPreviewView: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  private enum FeedbackStatus {
    case pending
    case submitted
    case skipped
    case error
  }

  private struct Option: Identifiable, Hashable {
    let id: String
    let title: String
  }

  @State private var status: FeedbackStatus
  @State private var experience: Option?
  @State private var rejoinIntent: Option?
  @State private var selectedReasons: Set<Option>

  private let onClose: () -> Void

  private let experiences = [
    Option(id: "POSITIVE", title: "좋았어요"),
    Option(id: "NEUTRAL", title: "괜찮았어요"),
    Option(id: "NOT_FOR_ME", title: "저와는 맞지 않았어요")
  ]
  private let rejoinOptions = [
    Option(id: "YES", title: "네"),
    Option(id: "UNSURE", title: "잘 모르겠어요"),
    Option(id: "NO", title: "아니요")
  ]
  private let reasons = [
    Option(id: "EASY_TO_TALK", title: "편하게 이야기할 수 있었어요"),
    Option(id: "PROMPT_HELPED", title: "질문이 대화에 도움이 됐어요"),
    Option(id: "SHARED_VALUES", title: "공감되는 가치관이 있었어요"),
    Option(id: "PACE_MISMATCH", title: "대화 속도가 맞지 않았어요"),
    Option(id: "FORMAT_NOT_FOR_ME", title: "이 대화 방식이 맞지 않았어요")
  ]

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String, onClose: @escaping () -> Void) {
    let initialStatus: FeedbackStatus
    switch step {
    case "feedback-submitted": initialStatus = .submitted
    case "feedback-skipped": initialStatus = .skipped
    case "feedback-error": initialStatus = .error
    default: initialStatus = .pending
    }

    _status = State(initialValue: initialStatus)
    let ready = step == "feedback-ready"
    _experience = State(
      initialValue: ready ? Option(id: "POSITIVE", title: "좋았어요") : nil
    )
    _rejoinIntent = State(
      initialValue: ready ? Option(id: "YES", title: "네") : nil
    )
    _selectedReasons = State(
      initialValue: ready
        ? [Option(id: "EASY_TO_TALK", title: "편하게 이야기할 수 있었어요")]
        : []
    )
    self.onClose = onClose
  }

  var body: some SwiftUI.View {
    Group {
      switch status {
      case .pending:
        pendingView
      case .submitted:
        resultView(
          image: DSKitAsset.Bx.firstChoice.swiftUIImage,
          title: "제출 완료 미리보기",
          body: "답변은 상대방에게 공개되지 않아요. 이 합성 상태는 실제로 저장되지 않았습니다."
        )
      case .skipped:
        resultView(
          image: DSKitAsset.Bx.noMudy.swiftUIImage,
          title: "피드백을 건너뛰었어요.",
          body: "답변을 만들거나 추정하지 않았어요. 이후 이용에도 영향을 주지 않습니다."
        )
      case .error:
        resultView(
          image: DSKitAsset.Bx.transferError.swiftUIImage,
          title: "피드백 상태를 확인하지 못했어요.",
          body: "종료된 대화 상태는 그대로 유지돼요. 연결이 안정되면 다시 확인할 수 있어요.",
          actionTitle: "다시 시도"
        ) {
          status = .pending
        }
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var pendingView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        feedbackHeader

        Text("대화는 어떠셨나요?")
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 24)

        Label("이 답변은 상대방에게 공개되지 않아요.", systemImage: "lock")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        Text("불편하거나 위험한 일이 있었다면 피드백 대신 뒤로 가서 안전 메뉴를 이용해 주세요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 10)

        feedbackSection(title: "오늘 대화 경험은 어땠나요?") {
          VStack(spacing: 8) {
            ForEach(experiences) { option in
              singleChoiceRow(option, selection: $experience)
            }
          }
        }

        feedbackSection(title: "이런 방식의 대화를 다시 해보고 싶나요?") {
          VStack(spacing: 8) {
            ForEach(rejoinOptions) { option in
              singleChoiceRow(option, selection: $rejoinIntent)
            }
          }
        }

        feedbackSection(title: "이유를 선택해 주세요 (선택, 최대 3개)") {
          VStack(spacing: 8) {
            ForEach(reasons) { option in
              multipleChoiceRow(option)
            }
          }
        }

        Label("자유 입력, 공개 점수, 자동 신고, 매칭 불이익을 만들지 않아요.", systemImage: "eye.slash")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 22)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 190)
    }
    .safeAreaInset(edge: .bottom) {
      VStack(spacing: 8) {
        Button("비공개로 제출") {
          status = .submitted
        }
        .buttonStyle(FeedbackPrimaryButtonStyle(accent: accent, foreground: background))
        .disabled(!canSubmit)
        .opacity(canSubmit ? 1 : 0.38)

        Button("건너뛰기") {
          experience = nil
          rejoinIntent = nil
          selectedReasons = []
          status = .skipped
        }
        .font(.headline)
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 48)

        Text("합성 미리보기 · 서버에 저장하지 않음")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }
      .padding(.horizontal, 20)
      .padding(.top, 10)
      .padding(.bottom, 12)
      .background(background)
    }
  }

  private var feedbackHeader: some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 4) {
          feedbackBackButton

          Text("비공개 피드백")
            .font(.headline.weight(.semibold))
            .foregroundStyle(accent)
            .fixedSize(horizontal: false, vertical: true)
        }
      } else {
        HStack {
          feedbackBackButton

          Spacer()

          Text("비공개 피드백")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(accent)
        }
      }
    }
    .frame(minHeight: 48)
  }

  private var feedbackBackButton: some SwiftUI.View {
      Button {
        onClose()
      } label: {
        Image(systemName: "chevron.left")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("종료된 대화로 돌아가기")
  }

  private func feedbackSection<Content: SwiftUI.View>(
    title: String,
    @ViewBuilder content: () -> Content
  ) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Text(title)
        .font(.headline)
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
      content()
    }
    .padding(.top, 28)
  }

  private func singleChoiceRow(
    _ option: Option,
    selection: Binding<Option?>
  ) -> some SwiftUI.View {
    let selected = selection.wrappedValue == option
    return Button {
      selection.wrappedValue = option
    } label: {
      HStack(spacing: 12) {
        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(selected ? accent : secondaryText)
        Text(option.title)
          .font(.body)
          .foregroundStyle(primaryText)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .padding(14)
      .frame(minHeight: 56)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
  }

  private func multipleChoiceRow(_ option: Option) -> some SwiftUI.View {
    let selected = selectedReasons.contains(option)
    let disabled = !selected && selectedReasons.count >= 3
    return Button {
      if selected {
        selectedReasons.remove(option)
      } else if selectedReasons.count < 3 {
        selectedReasons.insert(option)
      }
    } label: {
      HStack(spacing: 12) {
        Image(systemName: selected ? "checkmark.square.fill" : "square")
          .font(.title3)
          .foregroundStyle(selected ? accent : secondaryText)
        Text(option.title)
          .font(.body)
          .foregroundStyle(primaryText)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .padding(14)
      .frame(minHeight: 56)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .disabled(disabled)
    .opacity(disabled ? 0.42 : 1)
    .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
  }

  private func resultView(
    image: SwiftUI.Image,
    title: String,
    body: String,
    actionTitle: String = "종료된 대화로 돌아가기",
    action: (() -> Void)? = nil
  ) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        Text("FALLING")
          .font(.caption.bold())
          .foregroundStyle(accent)
          .frame(minHeight: 48)

        image
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: 220)
          .accessibilityHidden(true)
          .padding(.top, 28)

        Text(title)
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 26)

        Text(body)
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)

        Label("공개 점수, 상대방 알림, 자동 신고, 매칭 불이익 없음", systemImage: "lock.shield")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 24)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 120)
    }
    .safeAreaInset(edge: .bottom) {
      Button(actionTitle) {
        if let action {
          action()
        } else {
          onClose()
        }
      }
      .buttonStyle(FeedbackPrimaryButtonStyle(accent: accent, foreground: background))
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .background(background)
    }
  }

  private var canSubmit: Bool {
    experience != nil && rejoinIntent != nil
  }
}

private struct FeedbackPrimaryButtonStyle: SwiftUI.ButtonStyle {
  let accent: Color
  let foreground: Color

  func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some SwiftUI.View {
    configuration.label
      .font(.headline)
      .foregroundStyle(foreground)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(accent.opacity(configuration.isPressed ? 0.78 : 1))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }
}
