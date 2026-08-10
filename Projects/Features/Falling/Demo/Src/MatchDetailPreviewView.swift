import DSKit
import SwiftUI

struct MatchDetailPreviewView: SwiftUI.View {
  private enum LoadState {
    case content
    case error
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var loadState: LoadState
  @State private var showsSafetySheet: Bool
  @State private var safetyResult: String?
  @State private var returnedToDiscovery = false

  private let missingOptional: Bool
  private let longIntroduction: Bool
  private let onClose: (() -> Void)?

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String, onClose: (() -> Void)? = nil) {
    missingOptional = step == "missing"
    longIntroduction = step == "long"
    self.onClose = onClose
    _loadState = State(initialValue: step == "error" ? .error : .content)
    _showsSafetySheet = State(initialValue: step == "safety")
    _safetyResult = State(
      initialValue: step == "reported"
        ? "신고 접수 합성 미리보기 · 실제 검토는 시작되지 않았어요."
        : step == "blocked" ? "차단 완료 합성 미리보기 · 실제 차단은 실행되지 않았어요." : nil
    )
  }

  var body: some SwiftUI.View {
    Group {
      if returnedToDiscovery {
        DiscoveryFlowPreviewView(
          startReady: false,
          startMatches: true,
          startEmpty: false,
          startError: false,
          startExploreEnd: false,
          startExploreComplete: false,
          startSafetyNotice: false,
          preselected: true
        )
      } else if loadState == .error {
        errorView
      } else {
        contentView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var contentView: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
          Text("").frame(height: 0).id("match-detail-top")
          header
          profileHero
            .padding(.top, 12)

          if let safetyResult {
            Label(safetyResult, systemImage: "checkmark.shield")
              .font(.footnote.weight(.semibold))
              .foregroundStyle(accent)
              .fixedSize(horizontal: false, vertical: true)
              .padding(14)
              .frame(maxWidth: .infinity, alignment: .leading)
              .background(accent.opacity(0.10))
              .clipShape(RoundedRectangle(cornerRadius: 8))
              .padding(.top, 14)
          }

          reasonCard
            .padding(.top, 18)
          introductionSection
            .padding(.top, 24)
          interestsSection
            .padding(.top, 24)
          lifestyleSection
            .padding(.top, 24)

          Label(
            "전화번호, 이메일, 생일, 선호 성별, 동의 기록은 공개 프로필에 포함하지 않아요.",
            systemImage: "lock.shield"
          )
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 24)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("match-detail-top", anchor: .top)
        }
      }
    }
    .confirmationDialog("안전 메뉴", isPresented: $showsSafetySheet, titleVisibility: .visible) {
      Button("신고 사유 선택으로 이동", role: .destructive) {
        safetyResult = "신고 접수 합성 미리보기 · 실제 검토는 시작되지 않았어요."
      }
      Button("이 프로필 차단", role: .destructive) {
        safetyResult = "차단 완료 합성 미리보기 · 실제 차단은 실행되지 않았어요."
      }
      Button("취소", role: .cancel) { }
    } message: {
      Text("합성 화면에서는 실제 신고·차단·회원 상태 변경을 실행하지 않아요.")
    }
  }

  private var header: some SwiftUI.View {
    HStack {
      Button {
        close()
      } label: {
        Image(systemName: "chevron.left")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("오늘 추천으로 돌아가기")

      Spacer()

      Button {
        showsSafetySheet = true
      } label: {
        Image(systemName: "ellipsis")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("안전 메뉴")
    }
  }

  private var profileHero: some SwiftUI.View {
    VStack(spacing: 0) {
      DSKitAsset.Bx.firstChoice.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: .infinity)
        .frame(height: dynamicTypeSize.isAccessibilitySize ? 170 : 300)
        .padding(22)
        .background(background)
        .accessibilityLabel("합성 캐릭터 프로필 이미지")

      VStack(alignment: .leading, spacing: 8) {
        Text("합성 프로필 A, 29")
          .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
          .foregroundStyle(primaryText)

        Label("서울 마포구 · 거친 지역", systemImage: "map")
          .font(.subheadline)
          .foregroundStyle(secondaryText)

        Text("실제 회원이나 개인정보가 아닌 결정적 화면 검증 데이터예요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(18)
    }
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private var reasonCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 9) {
      Label("오늘 이 프로필을 보는 이유", systemImage: "sparkles")
        .font(.headline)
        .foregroundStyle(primaryText)
      Text("같은 오늘의 주제 ‘오늘의 쉼’을 선택했어요.")
        .font(.body.weight(.semibold))
        .foregroundStyle(accent)
      Text("추천 이유는 확인 가능한 공통 선택만 설명하며, 궁합이나 성공 가능성을 뜻하지 않아요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private var introductionSection: some SwiftUI.View {
    detailSection(title: "자기소개", symbol: "text.quote") {
      if missingOptional {
        emptyOptionalRow("아직 자기소개를 입력하지 않았어요.")
      } else {
        Text(introduction)
          .font(.body)
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(18)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))
      }
    }
  }

  private var interestsSection: some SwiftUI.View {
    detailSection(title: "관심사와 관계 취향", symbol: "heart.text.square") {
      if missingOptional {
        emptyOptionalRow("아직 선택한 관심사나 관계 취향이 없어요.")
      } else {
        VStack(alignment: .leading, spacing: 16) {
          chipGroup(title: "관심사", values: ["산책", "전시", "커피"])
          chipGroup(title: "알아가고 싶은 사람", values: ["대화가 편한", "배려하는"])
        }
        .padding(18)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
      }
    }
  }

  private var lifestyleSection: some SwiftUI.View {
    detailSection(title: "기본 정보", symbol: "person.text.rectangle") {
      if missingOptional {
        emptyOptionalRow("선택 생활 정보는 아직 입력하지 않았어요.")
      } else {
        VStack(alignment: .leading, spacing: 14) {
          infoRow(title: "키", value: "168cm")
          infoRow(title: "흡연", value: "하지 않아요")
          infoRow(title: "음주", value: "가끔")
          infoRow(title: "종교", value: "선택하지 않음")
        }
        .padding(18)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
      }
    }
  }

  private func detailSection<Content: SwiftUI.View>(
    title: String,
    symbol: String,
    @ViewBuilder content: () -> Content
  ) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Label(title, systemImage: symbol)
        .font(.headline)
        .foregroundStyle(primaryText)
      content()
    }
  }

  private func emptyOptionalRow(_ text: String) -> some SwiftUI.View {
    Label(text, systemImage: "minus.circle")
      .font(.body)
      .foregroundStyle(secondaryText)
      .fixedSize(horizontal: false, vertical: true)
      .padding(18)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func chipGroup(title: String, values: [String]) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 9) {
      Text(title)
        .font(.footnote)
        .foregroundStyle(secondaryText)
      FlowLayout(spacing: 8) {
        ForEach(values, id: \.self) { value in
          Text(value)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(primaryText)
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(elevatedSurface)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
      }
    }
  }

  private func infoRow(title: String, value: String) -> some SwiftUI.View {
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
  }

  private var introduction: String {
    if longIntroduction {
      return "처음에는 조용한 편이지만 편안해지면 오래 이야기하는 걸 좋아해요. 주말에는 동네를 천천히 걷거나 작은 전시를 보고, 마음에 든 카페에서 서로의 일주일을 나누는 시간을 좋아합니다. 서두르기보다 서로의 속도를 존중하며 자연스럽게 알아가고 싶어요."
    }
    return "서두르지 않고 편안한 대화를 나누며 천천히 알아가고 싶어요."
  }

  private var errorView: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      header
      DSKitAsset.Bx.transferError.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: .infinity)
        .frame(height: dynamicTypeSize.isAccessibilitySize ? 180 : 260)
        .padding(.top, 50)
        .accessibilityHidden(true)
      Text("프로필을 불러오지 못했어요.")
        .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 24)
      Text("연결이 안정되면 같은 추천에서 다시 확인할 수 있어요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)
      Button("다시 시도") { loadState = .content }
        .buttonStyle(MatchDetailPrimaryButtonStyle(accent: accent, foreground: background))
        .padding(.top, 28)
      Spacer()
    }
    .padding(.horizontal, 20)
  }

  private func close() {
    if let onClose { onClose() } else { returnedToDiscovery = true }
  }
}

private struct FlowLayout: Layout {
  let spacing: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    arrange(proposal: proposal, subviews: subviews).size
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let result = arrange(proposal: proposal, subviews: subviews)
    for (index, point) in result.points.enumerated() {
      subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
    }
  }

  private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, points: [CGPoint]) {
    let width = proposal.width ?? 320
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rowHeight: CGFloat = 0
    var points: [CGPoint] = []
    for subview in subviews {
      let size = subview.sizeThatFits(.unspecified)
      if x > 0 && x + size.width > width {
        x = 0
        y += rowHeight + spacing
        rowHeight = 0
      }
      points.append(CGPoint(x: x, y: y))
      x += size.width + spacing
      rowHeight = max(rowHeight, size.height)
    }
    return (CGSize(width: width, height: y + rowHeight), points)
  }
}

private struct MatchDetailPrimaryButtonStyle: SwiftUI.ButtonStyle {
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
