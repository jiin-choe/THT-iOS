import DSKit
import SwiftUI

struct ReceivedLikesPreviewView: SwiftUI.View {
  private enum LoadState {
    case content
    case loading
    case error
  }

  private enum DecisionKind {
    case accept
    case reject
  }

  private enum DecisionState {
    case idle
    case pending(DecisionKind, Int)
    case failed(DecisionKind, Int, String)
    case matched(ContractLike, Int)
    case invalidMatch(ContractLike)
  }

  private struct ContractLike: Identifiable, Hashable {
    let receiptID: Int
    let dailyTopicID: Int
    let senderReference: String
    let topic: String
    let issue: String
    let displayName: String
    let age: Int
    let coarseAddress: String
    let receivedAt: String
    let artworkIndex: Int

    var id: Int { receiptID }
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var loadState: LoadState
  @State private var likes: [ContractLike]
  @State private var decisionState: DecisionState
  @State private var pageMessage: String?
  @State private var privateViewEnabled: Bool
  @State private var revealedReceipts: Set<Int> = []
  @State private var selectedConversation: ContractLike?

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let initialLikes: [ContractLike]
    switch step {
    case "empty":
      initialLikes = []
    case "long":
      initialLikes = [Self.longLike] + Self.fixtureLikes.dropFirst()
    default:
      initialLikes = Self.fixtureLikes
    }

    _likes = State(initialValue: Array(initialLikes))
    _loadState = State(initialValue: step == "loading" ? .loading : step == "error" ? .error : .content)
    _privateViewEnabled = State(initialValue: step == "private")

    switch step {
    case "more-loading":
      _decisionState = State(initialValue: .idle)
      _pageMessage = State(initialValue: "이전 좋아요를 불러오는 중이에요.")
    case "more-error":
      _decisionState = State(initialValue: .idle)
      _pageMessage = State(initialValue: "이전 좋아요를 불러오지 못했어요. 지금 목록은 그대로 유지했어요.")
    case "accepting":
      _decisionState = State(initialValue: .pending(.accept, Self.fixtureLikes[0].id))
      _pageMessage = State(initialValue: nil)
    case "matched":
      _decisionState = State(initialValue: .matched(Self.fixtureLikes[0], 101))
      _pageMessage = State(initialValue: nil)
    case "accept-error":
      _decisionState = State(initialValue: .failed(.accept, Self.fixtureLikes[0].id, "관심을 보내지 못했어요. 이 프로필은 목록에 그대로 있어요."))
      _pageMessage = State(initialValue: nil)
    case "non-match":
      _decisionState = State(initialValue: .invalidMatch(Self.fixtureLikes[0]))
      _pageMessage = State(initialValue: nil)
    case "rejecting":
      _decisionState = State(initialValue: .pending(.reject, Self.fixtureLikes[0].id))
      _pageMessage = State(initialValue: nil)
    case "rejected":
      _decisionState = State(initialValue: .idle)
      _likes = State(initialValue: Array(Self.fixtureLikes.dropFirst()))
      _pageMessage = State(initialValue: "미리보기 상대 A님을 다음에 보기로 처리했어요.")
    case "reject-error":
      _decisionState = State(initialValue: .failed(.reject, Self.fixtureLikes[0].id, "처리를 완료하지 못했어요. 이 프로필은 목록에 그대로 있어요."))
      _pageMessage = State(initialValue: nil)
    default:
      _decisionState = State(initialValue: .idle)
      _pageMessage = State(initialValue: nil)
    }
  }

  var body: some SwiftUI.View {
    NavigationStack {
      Group {
        switch loadState {
        case .content:
          content
        case .loading:
          loadingView
        case .error:
          errorView
        }
      }
      .background(background.ignoresSafeArea())
      .navigationDestination(item: $selectedConversation) { like in
        FirstConversationPreviewView(step: "new", partnerName: like.displayName) {
          selectedConversation = nil
        }
      }
    }
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var content: some SwiftUI.View {
    VStack(spacing: 0) {
      header

      if privateViewEnabled {
        privacyNotice
          .padding(.horizontal, 20)
          .padding(.bottom, 10)
      }

      if let pageMessage {
        pageStatus(pageMessage)
      }

      switch decisionState {
      case let .matched(like, roomID):
        matchedView(like, roomID: roomID)
      case let .invalidMatch(like):
        invalidMatchView(like)
      default:
        if likes.isEmpty {
          emptyView
        } else {
          listView
        }
      }
    }
  }

  private var header: some SwiftUI.View {
    HStack(alignment: .center, spacing: 12) {
      VStack(alignment: .leading, spacing: 3) {
        Text("받은 좋아요")
          .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
        Text(likes.isEmpty ? "새로운 인연을 기다리고 있어요" : "\(likes.count)명이 대화를 기다려요")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }

      Spacer(minLength: 8)

      Button {
        privateViewEnabled.toggle()
        revealedReceipts.removeAll()
      } label: {
        Image(systemName: privateViewEnabled ? "eye.slash.fill" : "eye.fill")
          .font(.headline)
          .foregroundStyle(privateViewEnabled ? accent : primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel(privateViewEnabled ? "Private View 끄기" : "Private View 켜기")
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 14)
  }

  private var privacyNotice: some SwiftUI.View {
    Label {
      Text("Private View가 사진을 가렸어요. 사진별로 직접 확인할 수 있어요.")
        .fixedSize(horizontal: false, vertical: true)
    } icon: {
      Image(systemName: "lock.shield.fill")
        .foregroundStyle(accent)
    }
    .font(.footnote.weight(.semibold))
    .foregroundStyle(primaryText)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(14)
    .background(accent.opacity(0.10))
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func pageStatus(_ message: String) -> some SwiftUI.View {
    let isError = message.contains("못했어요")
    let isLoading = message.contains("중이에요")

    return HStack(alignment: .top, spacing: 10) {
      if isLoading {
        ProgressView().tint(accent)
      } else {
        Image(systemName: isError ? "exclamationmark.arrow.triangle.2.circlepath" : "checkmark.circle.fill")
          .foregroundStyle(isError ? secondaryText : accent)
      }

      Text(message)
        .font(.footnote.weight(.semibold))
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)

      Spacer(minLength: 0)

      if isError {
        Button("재시도") {
          pageMessage = "이전 좋아요를 불러왔어요."
        }
        .font(.footnote.bold())
        .foregroundStyle(accent)
        .frame(minHeight: 44)
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 8)
    .background(surface)
  }

  private var listView: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        LazyVStack(spacing: 12) {
          Text("")
            .frame(height: 0)
            .id("likes-top")

          ForEach(likes) { like in
            likeCard(like)
          }

          Label(
            "합성 데이터만 사용하며 연락처, 정밀 위치, 실제 프로필을 읽지 않아요.",
            systemImage: "lock.shield"
          )
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal, 4)
          .padding(.vertical, 14)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("likes-top", anchor: .top)
        }
      }
    }
  }

  private func likeCard(_ like: ContractLike) -> some SwiftUI.View {
    let isPending = pendingReceipt == like.id
    let errorMessage = decisionError(for: like.id)

    return VStack(alignment: .leading, spacing: 14) {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 13) {
          profileHeader(like)
          topicBlock(like)
        }
      } else {
        HStack(alignment: .top, spacing: 14) {
          profileArtwork(like)
          VStack(alignment: .leading, spacing: 10) {
            profileText(like)
            topicBlock(like)
          }
        }
      }

      if let errorMessage {
        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
          .font(.footnote.weight(.semibold))
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(12)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(Color.red.opacity(0.14))
          .clipShape(RoundedRectangle(cornerRadius: 6))
      }

      if dynamicTypeSize.isAccessibilitySize {
        VStack(spacing: 8) {
          decisionButton("다음에", symbol: "clock", prominent: false, disabled: anyDecisionPending) {
            decide(.reject, like: like)
          }
          decisionButton("대화하기", symbol: "bubble.left.and.bubble.right.fill", prominent: true, disabled: anyDecisionPending) {
            decide(.accept, like: like)
          }
        }
      } else {
        HStack(spacing: 10) {
          decisionButton("다음에", symbol: "clock", prominent: false, disabled: anyDecisionPending) {
            decide(.reject, like: like)
          }
          decisionButton("대화하기", symbol: "bubble.left.and.bubble.right.fill", prominent: true, disabled: anyDecisionPending) {
            decide(.accept, like: like)
          }
        }
      }

      if isPending {
        HStack(spacing: 9) {
          ProgressView().tint(accent)
          Text(pendingCopy)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
      }
    }
    .padding(16)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .contain)
  }

  private func profileHeader(_ like: ContractLike) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 13) {
      profileArtwork(like)
      profileText(like)
    }
  }

  private func profileArtwork(_ like: ContractLike) -> some SwiftUI.View {
    ZStack {
      RoundedRectangle(cornerRadius: 8)
        .fill(artworkColor(like.artworkIndex))

      Image(systemName: artworkSymbol(like.artworkIndex))
        .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 34 : 38, weight: .medium))
        .foregroundStyle(background.opacity(0.82))

      if privateViewEnabled && !revealedReceipts.contains(like.id) {
        RoundedRectangle(cornerRadius: 8)
          .fill(.ultraThinMaterial)
        VStack(spacing: 4) {
          Image(systemName: "eye.slash.fill")
            .font(.headline)
          Text("사진 보기")
            .font(.caption2.bold())
        }
        .foregroundStyle(primaryText)
      }
    }
    .frame(width: 88, height: 108)
    .contentShape(Rectangle())
    .onTapGesture {
      guard privateViewEnabled else { return }
      revealedReceipts.insert(like.id)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(privateViewEnabled && !revealedReceipts.contains(like.id) ? "가려진 합성 프로필 사진" : "합성 프로필 그림")
    .accessibilityHint(privateViewEnabled && !revealedReceipts.contains(like.id) ? "두 번 탭하여 이 사진만 보기" : "")
    .accessibilityAddTraits(privateViewEnabled && !revealedReceipts.contains(like.id) ? .isButton : [])
    .accessibilityAction {
      guard privateViewEnabled else { return }
      revealedReceipts.insert(like.id)
    }
  }

  private func profileText(_ like: ContractLike) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 5) {
      HStack(alignment: .firstTextBaseline, spacing: 7) {
        Text(like.displayName)
          .font(.headline)
          .foregroundStyle(primaryText)
          .lineLimit(2)
        Text("만 \(like.age)세")
          .font(.subheadline)
          .foregroundStyle(secondaryText)
      }

      Label(like.coarseAddress, systemImage: "mappin.and.ellipse")
        .font(.footnote)
        .foregroundStyle(secondaryText)

      Text(like.receivedAt)
        .font(.caption)
        .foregroundStyle(secondaryText)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
  }

  private func topicBlock(_ like: ContractLike) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: 4) {
      Text(like.topic)
        .font(.caption.weight(.semibold))
        .foregroundStyle(accent)
      Text(like.issue)
        .font(.subheadline)
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(11)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(elevatedSurface)
    .clipShape(RoundedRectangle(cornerRadius: 6))
    .accessibilityElement(children: .combine)
  }

  private func decisionButton(
    _ title: String,
    symbol: String,
    prominent: Bool,
    disabled: Bool,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    Button(action: action) {
      Label(title, systemImage: symbol)
        .font(.subheadline.bold())
        .foregroundStyle(prominent ? background : primaryText)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(prominent ? accent : elevatedSurface)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
    .buttonStyle(.plain)
    .disabled(disabled)
    .opacity(disabled ? 0.58 : 1)
  }

  private func matchedView(_ like: ContractLike, roomID: Int) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 22) {
        DSKitAsset.Bx.noMudy.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 140 : 190)
          .accessibilityLabel("매칭 완료 합성 캐릭터")

        VStack(spacing: 8) {
          Text("\(like.displayName)님과 대화가 열렸어요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text("서버가 상호 관심과 대화방을 함께 확인한 경우에만 이 화면으로 이동해요.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        VStack(spacing: 0) {
          summaryRow("상호 관심", "확인됨 · 합성")
          Divider().overlay(elevatedSurface)
          summaryRow("대화방 참조", "서버 소유 #\(roomID) · 합성")
        }
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))

        decisionButton("첫 대화 시작하기", symbol: "arrow.right", prominent: true, disabled: false) {
          selectedConversation = like
        }

        Button("받은 좋아요로 돌아가기") {
          decisionState = .idle
          likes.removeAll { $0.id == like.id }
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .frame(minHeight: 44)
      }
      .padding(.horizontal, 24)
      .padding(.top, 26)
      .padding(.bottom, 28)
    }
  }

  private func invalidMatchView(_ like: ContractLike) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 20) {
        Image(systemName: "bubble.left.and.exclamationmark.bubble.right")
          .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 52 : 66))
          .foregroundStyle(accent)
          .frame(width: 88, height: 88)

        VStack(spacing: 8) {
          Text("아직 대화를 열 수 없어요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
          Text("상호 관심 여부 또는 대화방 정보가 확인되지 않았어요. \(like.displayName)님의 프로필은 목록에 그대로 유지했어요.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        decisionButton("목록으로 돌아가기", symbol: "arrow.left", prominent: true, disabled: false) {
          decisionState = .idle
        }
      }
      .padding(.horizontal, 24)
      .padding(.top, 44)
      .padding(.bottom, 28)
    }
  }

  private var emptyView: some SwiftUI.View {
    VStack(spacing: 18) {
      Spacer(minLength: 20)
      DSKitAsset.Bx.noLike.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 150 : 210)
        .accessibilityLabel("받은 좋아요 없음 합성 캐릭터")
      Text("아직 도착한 좋아요가 없어요")
        .font(.title2.bold())
        .foregroundStyle(primaryText)
      Text("오늘의 추천에서 관심을 표현하면\n새로운 인연이 여기에 도착할 수 있어요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      Spacer()
    }
    .padding(.horizontal, 24)
  }

  private var loadingView: some SwiftUI.View {
    VStack(spacing: 16) {
      ProgressView().tint(accent).controlSize(.large)
      Text("받은 좋아요를 불러오는 중이에요")
        .font(.headline)
        .foregroundStyle(primaryText)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var errorView: some SwiftUI.View {
    VStack(spacing: 18) {
      Image(systemName: "exclamationmark.arrow.triangle.2.circlepath")
        .font(.system(size: 58))
        .foregroundStyle(accent)
      Text("좋아요를 불러오지 못했어요")
        .font(.title2.bold())
        .foregroundStyle(primaryText)
      Text("프로필을 임의로 채우지 않았어요. 연결을 확인한 뒤 다시 시도해 주세요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      decisionButton("다시 시도", symbol: "arrow.clockwise", prominent: true, disabled: false) {
        loadState = .content
      }
    }
    .padding(.horizontal, 24)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func summaryRow(_ title: String, _ value: String) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 5) {
          Text(title).foregroundStyle(secondaryText)
          Text(value).foregroundStyle(primaryText)
        }
      } else {
        HStack(spacing: 12) {
          Text(title).foregroundStyle(secondaryText)
          Spacer(minLength: 8)
          Text(value).foregroundStyle(primaryText)
        }
      }
    }
    .font(.subheadline)
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private var pendingReceipt: Int? {
    if case let .pending(_, receiptID) = decisionState { return receiptID }
    return nil
  }

  private var anyDecisionPending: Bool {
    pendingReceipt != nil
  }

  private var pendingCopy: String {
    guard case let .pending(kind, _) = decisionState else { return "" }
    return kind == .accept ? "상호 관심과 대화방을 확인하는 중이에요." : "다음에 보기 결과를 저장하는 중이에요."
  }

  private func decisionError(for receiptID: Int) -> String? {
    guard case let .failed(_, failedReceiptID, message) = decisionState,
          failedReceiptID == receiptID else { return nil }
    return message
  }

  private func decide(_ kind: DecisionKind, like: ContractLike) {
    guard !anyDecisionPending else { return }

    switch kind {
    case .accept:
      decisionState = .matched(like, 101)
    case .reject:
      likes.removeAll { $0.id == like.id }
      decisionState = .idle
      pageMessage = "\(like.displayName)님을 다음에 보기로 처리했어요."
    }
  }

  private func artworkColor(_ index: Int) -> Color {
    switch index % 4 {
    case 0: return accent
    case 1: return Color(asset: DSKitAsset.Color.neutral300)
    case 2: return Color.red.opacity(0.82)
    default: return Color.white.opacity(0.78)
    }
  }

  private func artworkSymbol(_ index: Int) -> String {
    ["sparkles", "moon.stars.fill", "music.note", "camera.fill"][index % 4]
  }

  private static let fixtureLikes = [
    ContractLike(
      receiptID: 1101,
      dailyTopicID: 71,
      senderReference: "preview-like-a",
      topic: "오늘의 취향",
      issue: "쉬는 날에는 동네 산책과 작은 전시를 즐겨요.",
      displayName: "미리보기 상대 A",
      age: 29,
      coarseAddress: "서울 동쪽 지역",
      receivedAt: "오늘 오후",
      artworkIndex: 0
    ),
    ContractLike(
      receiptID: 1100,
      dailyTopicID: 70,
      senderReference: "preview-like-b",
      topic: "요즘 빠진 것",
      issue: "좋아하는 음악을 서로 한 곡씩 추천해 보고 싶어요.",
      displayName: "미리보기 상대 B",
      age: 31,
      coarseAddress: "경기 남부 지역",
      receivedAt: "어제",
      artworkIndex: 1
    ),
    ContractLike(
      receiptID: 1099,
      dailyTopicID: 69,
      senderReference: "preview-like-c",
      topic: "함께하고 싶은 일",
      issue: "카메라 한 대 들고 새로운 골목을 천천히 걷고 싶어요.",
      displayName: "미리보기 상대 C",
      age: 28,
      coarseAddress: "인천 중심 지역",
      receivedAt: "이틀 전",
      artworkIndex: 2
    )
  ]

  private static let longLike = ContractLike(
    receiptID: 1201,
    dailyTopicID: 79,
    senderReference: "preview-like-long",
    topic: "대화를 오래 이어가게 만드는 서로의 취향과 생활 리듬",
    issue: "서두르지 않고 서로가 편한 속도를 확인하며, 주말에는 조용한 공간에서 길게 대화하는 시간을 좋아해요.",
    displayName: "아주 긴 미리보기 상대 이름",
    age: 30,
    coarseAddress: "대한민국 수도권의 넓은 지역 범위",
    receivedAt: "오늘 조금 전",
    artworkIndex: 3
  )
}
