import DSKit
import SwiftUI

struct DiscoveryFlowPreviewView: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  private struct Topic: Identifiable, Equatable {
    let id: String
    let title: String
    let prompt: String
    let symbol: String
  }

  private let topics = [
    Topic(id: "rest", title: "오늘의 쉼", prompt: "쉬는 날 가장 하고 싶은 일은?", symbol: "cup.and.saucer.fill"),
    Topic(id: "taste", title: "취향 발견", prompt: "요즘 자주 듣는 음악은?", symbol: "music.note"),
    Topic(id: "walk", title: "동네 산책", prompt: "함께 걷고 싶은 장소는?", symbol: "figure.walk"),
    Topic(id: "values", title: "작은 가치관", prompt: "약속에서 가장 중요한 것은?", symbol: "sparkles")
  ]

  @State private var selectedTopic: Topic?
  @State private var isReady: Bool
  @State private var isShowingMatches: Bool
  @State private var currentProfileIndex = 0
  @State private var showsSafetyNotice = false

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(startReady: Bool, startMatches: Bool, preselected: Bool) {
    _isReady = State(initialValue: startReady)
    _isShowingMatches = State(initialValue: startMatches)
    _selectedTopic = State(initialValue: preselected ? topics[0] : nil)
  }

  var body: some SwiftUI.View {
    Group {
      if isShowingMatches {
        matchesView
      } else if isReady {
        readyView
      } else {
        topicView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var topicView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader(title: "오늘의 주제")

        Text("오늘 어떤 이야기로\n사람을 만나볼까요?")
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 34)

        Text("가입 정보가 아니라 오늘의 추천과 첫 대화를 위한 한 가지 선택이에요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .padding(.top, 14)
          .fixedSize(horizontal: false, vertical: true)

        Text("하나만 선택")
          .font(.headline)
          .foregroundStyle(primaryText)
          .padding(.top, 32)
          .padding(.bottom, 10)

        VStack(spacing: 10) {
          ForEach(topics) { topic in
            topicButton(topic)
          }
        }

        Label("선택은 다음 주제 갱신 전까지 유지되며 프로필에는 표시되지 않아요.", systemImage: "eye.slash")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .padding(.top, 20)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 124)
    }
    .safeAreaInset(edge: .bottom) {
      VStack(spacing: 8) {
        Button("이 주제로 추천 보기") {
          withAnimation(.easeOut(duration: 0.24)) {
            isReady = true
          }
        }
        .buttonStyle(PrimaryPreviewButtonStyle(accent: accent, foreground: background))
        .disabled(selectedTopic == nil)
        .opacity(selectedTopic == nil ? 0.38 : 1)

        Text("합성 미리보기 · 서버에 저장하지 않음")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }
      .padding(.horizontal, 20)
      .padding(.top, 10)
      .padding(.bottom, 8)
      .background(background)
    }
  }

  private var readyView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader(title: "추천 준비")

        DSKitAsset.Bx.firstChoice.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: 210)
          .accessibilityHidden(true)
          .padding(.top, 26)

        Text("오늘의 주제가\n준비됐어요.")
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 18)

        if let selectedTopic {
          HStack(spacing: 14) {
            Image(systemName: selectedTopic.symbol)
              .font(.title3.weight(.semibold))
              .foregroundStyle(background)
              .frame(width: 46, height: 46)
              .background(accent)
              .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 3) {
              Text(selectedTopic.title)
                .font(.headline)
                .foregroundStyle(primaryText)
              Text(selectedTopic.prompt)
                .font(.subheadline)
                .foregroundStyle(secondaryText)
            }
          }
          .padding(.top, 26)
          .accessibilityElement(children: .combine)
        }

        VStack(alignment: .leading, spacing: 16) {
          infoRow(symbol: "person.2", title: "오늘 추천 5명", body: "같은 주제를 고른 사람부터 보여드려요.")
          infoRow(symbol: "message", title: "첫 대화 힌트", body: "선택한 질문으로 자연스럽게 시작할 수 있어요.")
        }
        .padding(.top, 30)

        Button("주제 다시 선택") {
          withAnimation(.easeOut(duration: 0.2)) {
            isReady = false
          }
        }
        .font(.headline)
        .foregroundStyle(primaryText)
        .frame(minHeight: 48)
        .padding(.top, 18)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 108)
    }
    .safeAreaInset(edge: .bottom) {
      Button("첫 추천 보기") {
        withAnimation(.easeOut(duration: 0.24)) {
          isShowingMatches = true
        }
      }
      .buttonStyle(PrimaryPreviewButtonStyle(accent: accent, foreground: background))
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .background(background)
      .accessibilityHint("미리보기에서는 실제 추천 요청을 보내지 않습니다")
    }
  }

  private var matchesView: some SwiftUI.View {
    VStack(spacing: 0) {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 8) {
            matchHeaderText
            Text("\(currentProfileIndex + 1) / 5")
              .font(.headline)
              .foregroundStyle(accent)
          }
        } else {
          HStack {
            matchHeaderText
            Spacer()
            Text("\(currentProfileIndex + 1) / 5")
              .font(.headline)
              .foregroundStyle(accent)
          }
        }
      }
      .padding(.horizontal, 20)
      .padding(.vertical, 14)

      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 16) {
          VStack(spacing: 0) {
            previewProfileImage
              .resizable()
              .scaledToFit()
              .frame(maxWidth: .infinity)
              .frame(height: 360)
              .padding(24)
              .background(background)
              .accessibilityLabel("합성 미리보기 캐릭터 이미지")

            VStack(alignment: .leading, spacing: 10) {
              HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                  Text("합성 미리보기 프로필 \(previewProfileLetter)")
                    .font(.title3.bold())
                    .foregroundStyle(primaryText)
                  Text("서울 서부 · 활동 범위 예시")
                    .font(.subheadline)
                    .foregroundStyle(secondaryText)
                }

                Spacer()

                Button {
                  showsSafetyNotice = true
                } label: {
                  Image(systemName: "ellipsis")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(primaryText)
                    .frame(width: 48, height: 48)
                }
                .accessibilityLabel("안전 메뉴")
              }

              Label("같은 오늘의 주제 · \(selectedTopic?.title ?? "오늘의 쉼")", systemImage: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(accent)

              Text("실제 회원 정보가 아닌 화면 검증용 프로필입니다. 선택 결과는 저장되거나 전송되지 않아요.")
                .font(.footnote)
                .foregroundStyle(secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
          }
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))

          Label("오늘 추천은 5명까지만 보여드려요. 더 둘러보기는 별도 선택입니다.", systemImage: "rectangle.stack")
            .font(.footnote)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 116)
      }
    }
    .safeAreaInset(edge: .bottom) {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(spacing: 10) {
            nextPreviewButton
            interestPreviewButton
          }
        } else {
          HStack(spacing: 20) {
            nextPreviewButton
            interestPreviewButton
          }
        }
      }
      .padding(.horizontal, 20)
      .padding(.top, 12)
      .padding(.bottom, 20)
      .background(background)
    }
    .alert("안전 메뉴 미리보기", isPresented: $showsSafetyNotice) {
      Button("확인", role: .cancel) { }
    } message: {
      Text("실제 신고나 차단은 실행하지 않습니다. 프로덕션에서는 사유 선택과 확인 단계를 분리합니다.")
    }
  }

  private var matchHeaderText: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 2) {
          Text("오늘 추천")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
          Text("같은 주제를 고른 합성 프로필")
            .font(.subheadline)
            .foregroundStyle(secondaryText)
    }
  }

  private var nextPreviewButton: some SwiftUI.View {
    matchActionButton(
      symbol: "xmark",
      label: "다음에",
      foreground: primaryText,
      backgroundColor: surface
    ) {
      advancePreviewProfile()
    }
  }

  private var interestPreviewButton: some SwiftUI.View {
    matchActionButton(
      symbol: "heart.fill",
      label: "관심 보내기",
      foreground: background,
      backgroundColor: accent
    ) {
      advancePreviewProfile()
    }
  }

  private var previewProfileImage: SwiftUI.Image {
    switch currentProfileIndex % 3 {
    case 1:
      return DSKitAsset.Bx.meetAll.swiftUIImage
    case 2:
      return DSKitAsset.Bx.noMudy.swiftUIImage
    default:
      return DSKitAsset.Bx.firstChoice.swiftUIImage
    }
  }

  private var previewProfileLetter: String {
    ["A", "B", "C"][currentProfileIndex % 3]
  }

  private func matchActionButton(
    symbol: String,
    label: String,
    foreground: Color,
    backgroundColor: Color,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    Button(action: action) {
      Label(label, systemImage: symbol)
        .font(.headline)
        .foregroundStyle(foreground)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityHint("합성 미리보기 화면만 다음 프로필로 바뀝니다")
  }

  private func advancePreviewProfile() {
    withAnimation(.easeOut(duration: 0.2)) {
      currentProfileIndex = (currentProfileIndex + 1) % 5
    }
  }

  private func brandHeader(title: String) -> some SwiftUI.View {
    HStack {
      Text("FALLING")
        .font(.caption.bold())
        .foregroundStyle(accent)
      Spacer()
      Text(title)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(accent)
    }
    .frame(minHeight: 48)
  }

  private func topicButton(_ topic: Topic) -> some SwiftUI.View {
    let selected = selectedTopic == topic
    return Button {
      selectedTopic = selected ? nil : topic
    } label: {
      HStack(spacing: 14) {
        Image(systemName: topic.symbol)
          .font(.title3.weight(.semibold))
          .foregroundStyle(selected ? background : accent)
          .frame(width: 44, height: 44)
          .background(selected ? accent : background)
          .clipShape(RoundedRectangle(cornerRadius: 6))

        VStack(alignment: .leading, spacing: 3) {
          Text(topic.title)
            .font(.headline)
            .foregroundStyle(selected ? background : primaryText)
          Text(topic.prompt)
            .font(.subheadline)
            .foregroundStyle(selected ? background.opacity(0.72) : secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }

        Spacer(minLength: 8)

        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(selected ? background : secondaryText)
      }
      .padding(14)
      .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
      .background(selected ? accent : surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
  }

  private func infoRow(symbol: String, title: String, body: String) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 14) {
      Image(systemName: symbol)
        .font(.title3)
        .foregroundStyle(accent)
        .frame(width: 28)
      VStack(alignment: .leading, spacing: 4) {
        Text(title)
          .font(.headline)
          .foregroundStyle(primaryText)
        Text(body)
          .font(.subheadline)
          .foregroundStyle(secondaryText)
      }
    }
    .accessibilityElement(children: .combine)
  }
}

private struct PrimaryPreviewButtonStyle: SwiftUI.ButtonStyle {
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
