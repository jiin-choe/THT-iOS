import DSKit
import SwiftUI

struct ChatRoomListPreviewView: SwiftUI.View {
  private enum LoadState {
    case content
    case loading
    case error
  }

  private struct ContractRoom: Identifiable, Hashable {
    let chatRoomIdx: Int
    let partnerName: String
    let partnerProfileURL: String
    let currentMessage: String
    let messageTime: String
    let isAvailableChat: Bool

    var id: Int { chatRoomIdx }
  }

  private struct RowPresentation {
    let unreadCount: Int?
    let artwork: Image
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var loadState: LoadState
  @State private var rooms: [ContractRoom]
  @State private var selectedRoom: ContractRoom?
  @State private var refreshMessage: String?
  @State private var refreshHasError: Bool

  private let showsNewTopicNotice: Bool

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let initialRooms: [ContractRoom]
    switch step {
    case "empty":
      initialRooms = []
    case "disabled":
      initialRooms = [Self.disabledRoom]
    case "long":
      initialRooms = [Self.longMessageRoom, Self.availableRooms[1]]
    case "new-match":
      initialRooms = [Self.newMatchRoom] + Self.availableRooms
    default:
      initialRooms = Self.availableRooms + [Self.disabledRoom]
    }

    _rooms = State(initialValue: initialRooms)
    _loadState = State(initialValue: step == "error" ? .error : step == "loading" ? .loading : .content)
    _refreshMessage = State(
      initialValue: step == "refresh-error"
        ? "새로고침하지 못했어요. 기존 대화는 그대로 유지했어요."
        : nil
    )
    _refreshHasError = State(initialValue: step == "refresh-error")
    showsNewTopicNotice = step == "new-match"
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
      .navigationDestination(item: $selectedRoom) { room in
        selectedRoomView(room)
      }
    }
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var content: some SwiftUI.View {
    VStack(spacing: 0) {
      header

      if showsNewTopicNotice {
        newTopicNotice
          .padding(.horizontal, 20)
          .padding(.bottom, 10)
      }

      if let refreshMessage {
        Label(refreshMessage, systemImage: refreshHasError ? "exclamationmark.arrow.triangle.2.circlepath" : "checkmark.circle")
          .font(.footnote.weight(.semibold))
          .foregroundStyle(refreshHasError ? secondaryText : accent)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 20)
          .padding(.vertical, 10)
          .background(surface)
      }

      if rooms.isEmpty {
        emptyView
      } else {
        roomList
      }
    }
  }

  private var header: some SwiftUI.View {
    HStack(alignment: .center, spacing: 12) {
      VStack(alignment: .leading, spacing: 3) {
        Text("채팅")
          .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
        Text("합성 대화 목록")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }

      Spacer(minLength: 8)

      Button {
        refresh()
      } label: {
        Image(systemName: "arrow.clockwise")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("대화 목록 새로고침")
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 14)
  }

  private var newTopicNotice: some SwiftUI.View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: "sparkles")
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 24, height: 24)

      VStack(alignment: .leading, spacing: 4) {
        Text("새로운 오늘의 주제가 열렸어요")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(primaryText)
        Text("추천은 아래 투핫 탭에서 확인할 수 있어요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }

      Spacer(minLength: 0)
    }
    .padding(14)
    .background(accent.opacity(0.10))
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .combine)
  }

  private var roomList: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        LazyVStack(spacing: 0) {
          Text("")
            .frame(height: 0)
            .id("chat-list-top")

          ForEach(rooms) { room in
            roomRow(room)
            Divider()
              .overlay(elevatedSurface)
              .padding(.leading, dynamicTypeSize.isAccessibilitySize ? 20 : 96)
          }

          Label(
            "이 목록은 합성 데이터만 사용하며 연락처, 위치, 알림, 실제 메시지를 읽지 않아요.",
            systemImage: "lock.shield"
          )
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal, 20)
          .padding(.vertical, 22)
        }
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("chat-list-top", anchor: .top)
        }
      }
    }
  }

  private func roomRow(_ room: ContractRoom) -> some SwiftUI.View {
    let presentation = rowPresentation(for: room)

    return Button {
      guard room.isAvailableChat else { return }
      selectedRoom = room
    } label: {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
              avatar(presentation.artwork, available: room.isAvailableChat)
              nameAndDate(room)
            }
            messageAndStatus(room, unreadCount: presentation.unreadCount)
          }
        } else {
          HStack(spacing: 14) {
            avatar(presentation.artwork, available: room.isAvailableChat)

            VStack(alignment: .leading, spacing: 7) {
              nameAndDate(room)
              messageAndStatus(room, unreadCount: presentation.unreadCount)
            }
          }
        }
      }
      .padding(.horizontal, 20)
      .padding(.vertical, 14)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .disabled(!room.isAvailableChat)
    .opacity(1)
    .accessibilityElement(children: .combine)
    .accessibilityLabel(accessibilityLabel(room, unreadCount: presentation.unreadCount))
    .accessibilityHint(room.isAvailableChat ? "두 번 탭하여 대화방 열기" : "이 대화방에서는 메시지를 보낼 수 없음")
  }

  private func avatar(_ artwork: Image, available: Bool) -> some SwiftUI.View {
    ZStack(alignment: .bottomTrailing) {
      artwork
        .resizable()
        .scaledToFit()
        .padding(9)
        .frame(width: 64, height: 64)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .saturation(available ? 1 : 0)
        .opacity(available ? 1 : 0.58)

      if !available {
        Image(systemName: "lock.fill")
          .font(.caption2.weight(.bold))
          .foregroundStyle(background)
          .frame(width: 24, height: 24)
          .background(secondaryText)
          .clipShape(Circle())
          .offset(x: 4, y: 4)
      }
    }
    .accessibilityHidden(true)
  }

  @ViewBuilder
  private func nameAndDate(_ room: ContractRoom) -> some SwiftUI.View {
    if dynamicTypeSize.isAccessibilitySize {
      VStack(alignment: .leading, spacing: 4) {
        Text(room.partnerName)
          .font(.headline)
          .foregroundStyle(room.isAvailableChat ? primaryText : secondaryText)
          .fixedSize(horizontal: false, vertical: true)

        Text(room.messageTime)
          .font(.caption)
          .foregroundStyle(secondaryText)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    } else {
      HStack(alignment: .firstTextBaseline, spacing: 8) {
        Text(room.partnerName)
          .font(.headline)
          .foregroundStyle(room.isAvailableChat ? primaryText : secondaryText)
          .lineLimit(1)

        Spacer(minLength: 8)

        Text(room.messageTime)
          .font(.caption)
          .foregroundStyle(secondaryText)
          .lineLimit(1)
      }
    }
  }

  private func messageAndStatus(_ room: ContractRoom, unreadCount: Int?) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 10) {
      VStack(alignment: .leading, spacing: 5) {
        Text(room.currentMessage)
          .font(.body)
          .foregroundStyle(secondaryText)
          .lineLimit(2)
          .multilineTextAlignment(.leading)
          .fixedSize(horizontal: false, vertical: true)

        if !room.isAvailableChat {
          Text("대화 종료")
            .font(.caption.weight(.semibold))
            .foregroundStyle(secondaryText)
        }
      }

      Spacer(minLength: 4)

      if let unreadCount, unreadCount > 0 {
        Text(unreadCount > 99 ? "99+" : "\(unreadCount)")
          .font(.caption2.bold())
          .foregroundStyle(background)
          .frame(minWidth: 24, minHeight: 24)
          .padding(.horizontal, unreadCount > 9 ? 4 : 0)
          .background(accent)
          .clipShape(Capsule())
          .accessibilityHidden(true)
      }
    }
  }

  private var emptyView: some SwiftUI.View {
    VStack(spacing: 18) {
      Spacer(minLength: 24)

      DSKitAsset.Bx.noMudy.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 150 : 210)
        .accessibilityLabel("대화가 없는 상태의 합성 캐릭터")

      VStack(spacing: 8) {
        Text("진행 중인 대화가 없어요")
          .font(.title2.bold())
          .foregroundStyle(primaryText)
          .multilineTextAlignment(.center)
        Text("새로운 추천은 투핫 탭에서 천천히 확인해 보세요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }

      Spacer(minLength: 24)
    }
    .padding(.horizontal, 28)
  }

  private var loadingView: some SwiftUI.View {
    VStack(spacing: 16) {
      ProgressView()
        .tint(accent)
        .scaleEffect(1.15)
      Text("대화 목록을 불러오고 있어요")
        .font(.body.weight(.semibold))
        .foregroundStyle(primaryText)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var errorView: some SwiftUI.View {
    VStack(spacing: 18) {
      DSKitAsset.Bx.transferError.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 150 : 210)
        .accessibilityLabel("불러오기 오류 합성 캐릭터")

      VStack(spacing: 8) {
        Text("대화 목록을 불러오지 못했어요")
          .font(.title2.bold())
          .foregroundStyle(primaryText)
          .multilineTextAlignment(.center)
        Text("연결을 확인한 뒤 다시 시도해 주세요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .multilineTextAlignment(.center)
      }

      Button("다시 시도") {
        loadState = .content
        rooms = Self.availableRooms + [Self.disabledRoom]
      }
      .font(.headline)
      .foregroundStyle(background)
      .frame(maxWidth: .infinity, minHeight: 52)
      .background(accent)
      .clipShape(RoundedRectangle(cornerRadius: 8))
      .padding(.top, 4)
    }
    .padding(.horizontal, 24)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func selectedRoomView(_ room: ContractRoom) -> some SwiftUI.View {
    VStack(spacing: 22) {
      DSKitAsset.Bx.meetAll.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 150 : 220)
        .accessibilityLabel("대화 시작 합성 캐릭터")

      VStack(spacing: 9) {
        Text(room.partnerName)
          .font(.title2.bold())
          .foregroundStyle(primaryText)
        Text("안전한 첫 대화를 준비했어요")
          .font(.body.weight(.semibold))
          .foregroundStyle(accent)
        Text("이 화면은 목록 선택 경로만 확인하며 실제 메시지를 보내거나 읽지 않아요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .padding(28)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(background.ignoresSafeArea())
    .navigationTitle("대화")
    .navigationBarTitleDisplayMode(.inline)
  }

  private func refresh() {
    refreshMessage = "최신 합성 대화 목록이에요."
    refreshHasError = false
  }

  private func rowPresentation(for room: ContractRoom) -> RowPresentation {
    switch room.chatRoomIdx {
    case 9101:
      return RowPresentation(unreadCount: 1, artwork: DSKitAsset.Bx.firstChoice.swiftUIImage)
    case 9102:
      return RowPresentation(unreadCount: nil, artwork: DSKitAsset.Bx.meetAll.swiftUIImage)
    case 9103:
      return RowPresentation(unreadCount: 12, artwork: DSKitAsset.Bx.noMudy.swiftUIImage)
    default:
      return RowPresentation(unreadCount: nil, artwork: DSKitAsset.Bx.noMudy.swiftUIImage)
    }
  }

  private func accessibilityLabel(_ room: ContractRoom, unreadCount: Int?) -> String {
    let unread = unreadCount.map { ", 읽지 않은 합성 메시지 \($0)개" } ?? ""
    let availability = room.isAvailableChat ? "" : ", 대화 종료"
    return "\(room.partnerName), \(room.currentMessage), \(room.messageTime)\(unread)\(availability)"
  }

  private static let availableRooms = [
    ContractRoom(
      chatRoomIdx: 9101,
      partnerName: "미리보기 상대 A",
      partnerProfileURL: "synthetic://profile-a",
      currentMessage: "전시 이야기 즐거웠어요. 다음 주제도 기대돼요.",
      messageTime: "오후 8:42",
      isAvailableChat: true
    ),
    ContractRoom(
      chatRoomIdx: 9102,
      partnerName: "미리보기 상대 B",
      partnerProfileURL: "synthetic://profile-b",
      currentMessage: "산책할 때 듣는 음악이 궁금해요.",
      messageTime: "어제",
      isAvailableChat: true
    )
  ]

  private static let newMatchRoom = ContractRoom(
    chatRoomIdx: 9103,
    partnerName: "새 매치 미리보기",
    partnerProfileURL: "synthetic://new-match",
    currentMessage: "매칭된 상대와 먼저 대화를 시작해 보세요.",
    messageTime: "방금",
    isAvailableChat: true
  )

  private static let disabledRoom = ContractRoom(
    chatRoomIdx: 9198,
    partnerName: "종료된 대화 미리보기",
    partnerProfileURL: "synthetic://disabled-room",
    currentMessage: "현재 메시지를 보낼 수 없습니다.",
    messageTime: "8월 8일",
    isAvailableChat: false
  )

  private static let longMessageRoom = ContractRoom(
    chatRoomIdx: 9199,
    partnerName: "긴 메시지 미리보기",
    partnerProfileURL: "synthetic://long-message",
    currentMessage: "오늘 이야기한 전시와 산책 코스가 정말 흥미로웠어요. 서두르지 않고 서로 편한 속도로 다음 이야기도 천천히 이어가면 좋겠어요.",
    messageTime: "오전 10:08",
    isAvailableChat: true
  )
}
