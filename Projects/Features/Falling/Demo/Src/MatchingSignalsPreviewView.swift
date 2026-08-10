import DSKit
import SwiftUI

struct MatchingSignalsPreviewView: SwiftUI.View {
  private enum ScreenState {
    case editor
    case saved
  }

  private enum ErrorState {
    case save
    case delete
  }

  private struct Option: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String?

    init(id: String, title: String, subtitle: String? = nil) {
      self.id = id
      self.title = title
      self.subtitle = subtitle
    }
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var screenState: ScreenState
  @State private var selectedWindows: Set<Option>
  @State private var relationshipIntent: Option?
  @State private var preferredPace: Option?
  @State private var errorState: ErrorState?
  @State private var notice: String?

  private let windows = [
    Option(id: "WEEKDAY_EVENING", title: "평일 저녁", subtitle: "퇴근·일과 후에 천천히"),
    Option(id: "WEEKEND_DAYTIME", title: "주말 낮", subtitle: "여유로운 낮 시간"),
    Option(id: "WEEKEND_EVENING", title: "주말 저녁", subtitle: "주말 하루를 마무리하며"),
    Option(id: "FLEXIBLE", title: "유연하게", subtitle: "정해진 시간대 없이")
  ]
  private let intents = [
    Option(id: "LONG_TERM", title: "장기적인 관계"),
    Option(id: "SERIOUS_DATING", title: "진지한 만남"),
    Option(id: "OPEN_TO_RELATIONSHIP", title: "좋은 관계에 열려 있어요"),
    Option(id: "FRIENDSHIP_FIRST", title: "친구처럼 알아가기")
  ]
  private let paces = [
    Option(id: "CHAT_FIRST", title: "대화를 충분히 먼저"),
    Option(id: "NATURAL", title: "자연스럽게"),
    Option(id: "MEET_WHEN_COMFORTABLE", title: "편안해지면 만나기")
  ]

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let startsSaved = step == "saved" || step == "reloaded" || step == "delete-error"
    let startsPopulated = startsSaved || step == "editing" || step == "max-three" || step == "save-error"
    let selectedWindowCount = step == "max-three" ? 3 : startsPopulated ? 2 : 0

    _screenState = State(initialValue: startsSaved ? .saved : .editor)
    _selectedWindows = State(initialValue: Set(windows.prefix(selectedWindowCount)))
    _relationshipIntent = State(initialValue: startsPopulated ? intents[0] : nil)
    _preferredPace = State(initialValue: startsPopulated ? paces[1] : nil)
    _errorState = State(
      initialValue: step == "save-error" ? .save : step == "delete-error" ? .delete : nil
    )
    _notice = State(
      initialValue: step == "reloaded"
        ? "저장된 합성 값을 다시 불러왔어요."
        : step == "deleted" ? "선택한 값을 모두 삭제했어요." : nil
    )
  }

  var body: some SwiftUI.View {
    Group {
      switch screenState {
      case .editor:
        editorView
      case .saved:
        savedView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var editorView: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
          Text("")
            .frame(height: 0)
            .id("editor-top")

        screenHeader(title: "MATCHING SETTINGS", status: "선택 사항")

        Text("나와 맞는 대화 방식을\n직접 알려주세요.")
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 22)

        Text("비슷한 시간대와 관계 방향을 비교할 때 참고할 수 있어요. 입력하지 않아도 모든 기능을 그대로 이용할 수 있어요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        privacyBanner
          .padding(.top, 18)

        if let notice {
          noticeBanner(notice)
            .padding(.top, 12)
        }

        if errorState == .save {
          errorBanner("저장하지 못했어요. 선택한 내용은 그대로 두었어요.")
            .padding(.top, 12)
        }

        optionSection(
          title: "대화하기 편한 시간",
          detail: "여러 개 선택 · 최대 3개",
          symbol: "clock"
        ) {
          VStack(spacing: 8) {
            ForEach(windows) { option in
              windowRow(option)
            }
          }
        }

        optionSection(
          title: "관계 방향",
          detail: "하나만 선택",
          symbol: "heart"
        ) {
          VStack(spacing: 8) {
            noneRow(title: "선택하지 않음", isSelected: relationshipIntent == nil) {
              relationshipIntent = nil
            }
            ForEach(intents) { option in
              singleChoiceRow(option, selection: $relationshipIntent)
            }
          }
        }

        optionSection(
          title: "천천히 알아가는 속도",
          detail: "하나만 선택",
          symbol: "figure.walk"
        ) {
          VStack(spacing: 8) {
            noneRow(title: "선택하지 않음", isSelected: preferredPace == nil) {
              preferredPace = nil
            }
            ForEach(paces) { option in
              singleChoiceRow(option, selection: $preferredPace)
            }
          }
        }

        Label(
          "정확한 일정, 현재 접속 여부, 위치, 대화 내용이나 행동을 추론하지 않아요.",
          systemImage: "eye.slash"
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 24)

        Button(errorState == .save ? "다시 저장" : "비공개로 저장") {
          errorState = nil
          notice = nil
          screenState = .saved
        }
        .buttonStyle(MatchingSignalsPrimaryButtonStyle(accent: accent, foreground: background))
        .disabled(!hasSelection)
        .opacity(hasSelection ? 1 : 0.38)
        .padding(.top, 24)

        Button("나중에") {
          notice = "아무 값도 저장하지 않았어요."
        }
        .font(.headline)
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 50)
        .padding(.top, 5)

        Text("합성 미리보기 · 서버 저장 및 추천 반영 없음")
          .font(.caption)
          .foregroundStyle(secondaryText)
          .frame(maxWidth: .infinity)
          .padding(.top, 5)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("editor-top", anchor: .top)
        }
      }
    }
  }

  private var savedView: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
          Text("")
            .frame(height: 0)
            .id("saved-top")

        screenHeader(title: "MATCHING SETTINGS", status: "나만 보기")

        Text("선택 내용을\n비공개로 정리했어요.")
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 22)

        Text("합성 미리보기라 실제로 저장되거나 추천 순위에 반영되지는 않았어요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        if let notice {
          noticeBanner(notice)
            .padding(.top, 14)
        }

        if errorState == .delete {
          errorBanner("삭제하지 못했어요. 기존 선택 내용은 그대로 유지했어요.")
            .padding(.top, 14)
        }

        summaryCard
          .padding(.top, 22)

        privacyBanner
          .padding(.top, 14)

        Button("선택 내용 수정") {
          errorState = nil
          notice = nil
          screenState = .editor
        }
        .buttonStyle(MatchingSignalsPrimaryButtonStyle(accent: accent, foreground: background))
        .padding(.top, 24)

        Button(errorState == .delete ? "삭제 다시 시도" : "선택 내용 모두 삭제") {
          errorState = nil
          selectedWindows = []
          relationshipIntent = nil
          preferredPace = nil
          notice = "선택한 값을 모두 삭제했어요."
          screenState = .editor
        }
        .font(.headline)
        .foregroundStyle(Color.red.opacity(0.84))
        .frame(maxWidth: .infinity, minHeight: 50)
        .padding(.top, 6)

        Text("삭제 뒤에는 합성 초안도 남기지 않아요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .frame(maxWidth: .infinity)
          .padding(.top, 5)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("saved-top", anchor: .top)
        }
      }
    }
  }

  private func screenHeader(title: String, status: String) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 6) {
          Text(title)
            .font(.caption.bold())
            .foregroundStyle(accent)
          headerStatus(status)
        }
      } else {
        HStack {
          Text(title)
            .font(.caption.bold())
            .foregroundStyle(accent)
          Spacer()
          headerStatus(status)
        }
      }
    }
    .frame(minHeight: 48)
  }

  private func headerStatus(_ text: String) -> some SwiftUI.View {
    Label(text, systemImage: "lock")
      .font(.caption.weight(.semibold))
      .foregroundStyle(accent)
      .padding(.horizontal, 10)
      .padding(.vertical, 7)
      .background(accent.opacity(0.12))
      .clipShape(RoundedRectangle(cornerRadius: 4))
      .fixedSize(horizontal: false, vertical: true)
  }

  private var privacyBanner: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 8) {
      Label("지금은 나에게만 보여요", systemImage: "lock.shield")
        .font(.headline)
        .foregroundStyle(primaryText)
      Text("공개 프로필, 대화 상대, 이벤트, 피드백 화면에는 나타나지 않으며 이 미리보기에서는 추천 순위에 사용하지 않아요.")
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

  private func optionSection<Content: SwiftUI.View>(
    title: String,
    detail: String,
    symbol: String,
    @ViewBuilder content: () -> Content
  ) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: symbol)
            Text(detail)
              .font(.footnote)
              .foregroundStyle(secondaryText)
          }
        } else {
          HStack(alignment: .firstTextBaseline) {
            Label(title, systemImage: symbol)
            Spacer()
            Text(detail)
              .font(.footnote)
              .foregroundStyle(secondaryText)
          }
        }
      }
      .font(.headline)
      .foregroundStyle(primaryText)
      .fixedSize(horizontal: false, vertical: true)
      content()
    }
    .padding(.top, 28)
  }

  private func windowRow(_ option: Option) -> some SwiftUI.View {
    let selected = selectedWindows.contains(option)
    let disabled = !selected && selectedWindows.count >= 3
    return Button {
      if selected {
        selectedWindows.remove(option)
      } else if selectedWindows.count < 3 {
        selectedWindows.insert(option)
      }
    } label: {
      HStack(spacing: 13) {
        Image(systemName: selected ? "checkmark.square.fill" : "square")
          .font(.title3)
          .foregroundStyle(selected ? accent : secondaryText)
        optionLabel(option)
      }
      .padding(14)
      .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .disabled(disabled)
    .opacity(disabled ? 0.42 : 1)
    .accessibilityValue(selected ? "선택됨" : disabled ? "최대 선택 수 도달" : "선택 안 됨")
  }

  private func singleChoiceRow(
    _ option: Option,
    selection: Binding<Option?>
  ) -> some SwiftUI.View {
    let selected = selection.wrappedValue == option
    return Button {
      selection.wrappedValue = option
    } label: {
      HStack(spacing: 13) {
        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(selected ? accent : secondaryText)
        optionLabel(option)
      }
      .padding(14)
      .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
  }

  private func noneRow(
    title: String,
    isSelected: Bool,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    Button(action: action) {
      HStack(spacing: 13) {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(isSelected ? accent : secondaryText)
        Text(title)
          .font(.body)
          .foregroundStyle(primaryText)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .padding(14)
      .frame(maxWidth: .infinity, minHeight: 58)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
  }

  private func optionLabel(_ option: Option) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 3) {
      Text(option.title)
        .font(.body)
        .foregroundStyle(primaryText)
      if let subtitle = option.subtitle {
        Text(subtitle)
          .font(.footnote)
          .foregroundStyle(secondaryText)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .fixedSize(horizontal: false, vertical: true)
  }

  private var summaryCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      Label("내 선택", systemImage: "slider.horizontal.3")
        .font(.title3.bold())
        .foregroundStyle(primaryText)

      Divider()
        .overlay(elevatedSurface)
        .padding(.vertical, 18)

      summaryRow(
        title: "대화 시간",
        value: selectedWindows.isEmpty
          ? "선택하지 않음"
          : windows.filter(selectedWindows.contains).map(\.title).joined(separator: " · ")
      )
      summaryRow(title: "관계 방향", value: relationshipIntent?.title ?? "선택하지 않음")
        .padding(.top, 16)
      summaryRow(title: "알아가는 속도", value: preferredPace?.title ?? "선택하지 않음")
        .padding(.top, 16)
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func summaryRow(title: String, value: String) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 5) {
      Text(title)
        .font(.footnote)
        .foregroundStyle(secondaryText)
      Text(value)
        .font(.body.weight(.semibold))
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var hasSelection: Bool {
    !selectedWindows.isEmpty || relationshipIntent != nil || preferredPace != nil
  }
}

private struct MatchingSignalsPrimaryButtonStyle: SwiftUI.ButtonStyle {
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
