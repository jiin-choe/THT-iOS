import DSKit
import SwiftUI

struct FirstConversationPreviewView: SwiftUI.View {
  private enum LoadState {
    case content
    case error
  }

  private enum ConnectionState: Equatable {
    case connected
    case reconnecting
    case disconnected
  }

  private struct Message: Identifiable, Equatable {
    enum Sender: Equatable {
      case partner
      case me
    }

    enum Content: Equatable {
      case text(String)
      case image(caption: String)
    }

    enum Delivery: Equatable {
      case delivered
      case sending
      case failed
    }

    let id: String
    let sender: Sender
    let content: Content
    let time: String
    var delivery: Delivery
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var loadState: LoadState
  @State private var connectionState: ConnectionState
  @State private var messages: [Message]
  @State private var draft: String
  @State private var showsSafetyMenu: Bool
  @State private var safetyResult: String?
  @State private var showsReportFlow = false
  @State private var showsBlockFlow = false
  @State private var returnedToList = false
  @FocusState private var inputFocused: Bool

  private let roomAvailable: Bool
  private let sendShouldFail: Bool
  private let focusesInputOnAppear: Bool
  private let partnerName: String
  private let onClose: (() -> Void)?

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(
    step: String,
    partnerName: String = "미리보기 상대 A",
    onClose: (() -> Void)? = nil
  ) {
    self.partnerName = partnerName
    self.onClose = onClose
    roomAvailable = step != "unavailable" && step != "blocked"
    sendShouldFail = step == "send-error"
    focusesInputOnAppear = step == "draft"

    _loadState = State(initialValue: step == "load-error" ? .error : .content)
    _connectionState = State(
      initialValue: step == "reconnecting"
        ? .reconnecting
        : step == "disconnected" ? .disconnected : .connected
    )
    _messages = State(initialValue: Self.messages(for: step))
    _draft = State(
      initialValue: step == "draft"
        ? "오늘의 쉼에 대해 이야기해볼까요? 저는 산책하며 쉬는 걸 좋아해요."
        : step == "send-error" ? "전시 이야기를 조금 더 나눠보고 싶어요." : ""
    )
    _showsSafetyMenu = State(initialValue: step == "safety")
    _safetyResult = State(
      initialValue: step == "reported"
        ? "신고 접수 합성 미리보기 · 실제 검토는 시작되지 않았어요."
        : step == "blocked" ? "차단 완료 합성 미리보기 · 실제 회원 상태는 바뀌지 않았어요." : nil
    )
  }

  var body: some SwiftUI.View {
    Group {
      if showsBlockFlow {
        UserBlockPreviewView(step: "confirm", partnerName: partnerName) {
          showsBlockFlow = false
        }
      } else if showsReportFlow {
        UserReportPreviewView(step: "selection", partnerName: partnerName) {
          showsReportFlow = false
        }
      } else if returnedToList {
        ChatRoomListPreviewView(step: "list")
      } else if loadState == .error {
        loadErrorView
      } else {
        conversationView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var conversationView: some SwiftUI.View {
    VStack(spacing: 0) {
      header

      if connectionState != .connected {
        connectionBanner
      }

      if !dynamicTypeSize.isAccessibilitySize {
        topicBanner
          .padding(.horizontal, 20)
      }

      if let safetyResult {
        Label(safetyResult, systemImage: "checkmark.shield")
          .font(.footnote.weight(.semibold))
          .foregroundStyle(accent)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 20)
          .padding(.vertical, 11)
          .background(accent.opacity(0.10))
      }

      messageSurface
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .layoutPriority(1)
    }
    .safeAreaInset(edge: .bottom, spacing: 0) {
      inputBar
    }
    .confirmationDialog("안전 메뉴", isPresented: $showsSafetyMenu, titleVisibility: .visible) {
      Button("신고 사유 선택", role: .destructive) {
        showsReportFlow = true
      }
      Button("이 상대 차단", role: .destructive) {
        showsBlockFlow = true
      }
      Button("대화방 나가기", role: .destructive) {
        close()
      }
      Button("취소", role: .cancel) { }
    } message: {
      Text("합성 화면에서는 실제 신고·차단·방 나가기를 실행하지 않아요.")
    }
    .onAppear {
      guard focusesInputOnAppear else { return }
      DispatchQueue.main.async {
        inputFocused = true
      }
    }
  }

  private var header: some SwiftUI.View {
    HStack(spacing: 8) {
      Button {
        close()
      } label: {
        Image(systemName: "chevron.left")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("채팅 목록으로 돌아가기")

      VStack(alignment: .leading, spacing: 2) {
        Text(partnerName)
          .font(.headline)
          .foregroundStyle(primaryText)
          .lineLimit(1)
        Text(connectionLabel)
          .font(.caption)
          .foregroundStyle(connectionState == .connected ? accent : secondaryText)
      }

      Spacer(minLength: 8)

      Button {
        showsSafetyMenu = true
      } label: {
        Image(systemName: "ellipsis")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("안전 메뉴")
    }
    .padding(.horizontal, 8)
    .padding(.vertical, 4)
    .background(background)
  }

  private var connectionBanner: some SwiftUI.View {
    HStack(alignment: .center, spacing: 10) {
      if connectionState == .reconnecting {
        ProgressView()
          .tint(accent)
      } else {
        Image(systemName: "wifi.slash")
          .foregroundStyle(secondaryText)
      }

      Text(
        connectionState == .reconnecting
          ? "연결을 다시 확인하고 있어요. 작성한 메시지는 유지돼요."
          : "연결이 끊겼어요. 다시 연결한 뒤 보낼 수 있어요."
      )
      .font(.footnote.weight(.semibold))
      .foregroundStyle(secondaryText)
      .fixedSize(horizontal: false, vertical: true)

      Spacer(minLength: 0)

      if connectionState == .disconnected {
        Button("재연결") {
          connectionState = .connected
        }
        .font(.footnote.bold())
        .foregroundStyle(accent)
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 10)
    .background(surface)
  }

  private var topicBanner: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 7) {
      Label("오늘의 대화 주제", systemImage: "quote.bubble")
        .font(.caption.weight(.semibold))
        .foregroundStyle(accent)
      Text("나에게 ‘오늘의 쉼’은 어떤 모습인가요?")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(14)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .padding(.vertical, 10)
    .accessibilityElement(children: .combine)
  }

  private var messageSurface: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        LazyVStack(spacing: 12) {
          Text("")
            .frame(height: 0)
            .id("conversation-top")

          if dynamicTypeSize.isAccessibilitySize {
            topicBanner
          }

          Text("2026년 8월 10일")
            .font(.caption)
            .foregroundStyle(secondaryText)
            .padding(.vertical, 6)

          if messages.isEmpty {
            emptyConversation
          } else {
            ForEach(messages) { message in
              messageRow(message)
                .id(message.id)
            }
          }

          Label(
            "합성 대화예요. 실제 회원, 메시지, 알림, 위치 정보는 사용하지 않아요.",
            systemImage: "lock.shield"
          )
          .font(.caption)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)
          .padding(.bottom, 10)
      }
        .padding(.horizontal, 20)
      }
      .scrollDismissesKeyboard(.interactively)
      .onAppear {
        if dynamicTypeSize.isAccessibilitySize {
          DispatchQueue.main.async {
            proxy.scrollTo("conversation-top", anchor: .top)
          }
        } else {
          scrollToBottom(proxy)
        }
      }
      .onChange(of: messages) { _, _ in
        scrollToBottom(proxy)
      }
    }
  }

  private var emptyConversation: some SwiftUI.View {
    VStack(spacing: 15) {
      DSKitAsset.Bx.meetAll.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 120 : 170)
        .accessibilityLabel("첫 대화를 기다리는 합성 캐릭터")

      VStack(spacing: 7) {
        Text(roomAvailable ? "아직 첫 메시지가 없어요" : "이 대화는 종료됐어요")
          .font(.headline)
          .foregroundStyle(primaryText)
          .multilineTextAlignment(.center)
        Text(
          roomAvailable
            ? "오늘의 주제로 가볍게 인사를 시작해 보세요."
            : "더 이상 메시지를 보낼 수 없지만 이전 상태는 확인할 수 있어요."
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      }

      if roomAvailable && connectionState == .connected {
        Button("주제로 첫 메시지 시작하기") {
          draft = "오늘의 쉼에 대해 이야기해볼까요? 저는 산책하며 쉬는 걸 좋아해요."
          inputFocused = true
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(elevatedSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
      }
    }
    .padding(.vertical, 22)
    .frame(maxWidth: .infinity)
  }

  @ViewBuilder
  private func messageRow(_ message: Message) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: message.sender == .me ? .trailing : .leading, spacing: 5) {
          messageBubble(message)

          if message.sender == .me {
            deliveryMetadata(message)
          } else {
            Text(message.time)
              .font(.caption2)
              .foregroundStyle(secondaryText)
          }
        }
        .frame(
          maxWidth: .infinity,
          alignment: message.sender == .me ? .trailing : .leading
        )
      } else {
        HStack(alignment: .bottom, spacing: 8) {
          if message.sender == .me {
            Spacer(minLength: 54)
            deliveryMetadata(message)
          }

          messageBubble(message)

          if message.sender == .partner {
            Text(message.time)
              .font(.caption2)
              .foregroundStyle(secondaryText)
            Spacer(minLength: 54)
          }
        }
        .frame(maxWidth: .infinity)
      }
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(messageAccessibilityLabel(message))
  }

  @ViewBuilder
  private func messageBubble(_ message: Message) -> some SwiftUI.View {
    switch message.content {
    case let .text(text):
      Text(text)
        .font(.body)
        .foregroundStyle(message.sender == .me ? background : primaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(message.sender == .me ? accent : surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 310 : 280, alignment: message.sender == .me ? .trailing : .leading)
    case let .image(caption):
      VStack(alignment: .leading, spacing: 8) {
        DSKitAsset.Bx.eventWin.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 120 : 170)
          .frame(maxWidth: .infinity)
          .background(background)
          .clipShape(RoundedRectangle(cornerRadius: 6))
          .accessibilityLabel("합성 이미지 메시지")
        Text(caption)
          .font(.footnote)
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(8)
      .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 300 : 260)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
  }

  @ViewBuilder
  private func deliveryMetadata(_ message: Message) -> some SwiftUI.View {
    VStack(alignment: .trailing, spacing: 3) {
      switch message.delivery {
      case .delivered:
        Text(message.time)
          .font(.caption2)
          .foregroundStyle(secondaryText)
      case .sending:
        ProgressView()
          .tint(secondaryText)
          .scaleEffect(0.75)
      case .failed:
        Text("전송 실패")
          .font(.caption2.weight(.semibold))
          .foregroundStyle(secondaryText)
        Button("재시도") {
          retry(message.id)
        }
        .font(.caption2.bold())
        .foregroundStyle(accent)
      }
    }
  }

  private var inputBar: some SwiftUI.View {
    VStack(spacing: 7) {
      if !roomAvailable {
        Text("종료된 대화에서는 메시지를 보낼 수 없어요.")
          .font(.caption)
          .foregroundStyle(secondaryText)
          .frame(maxWidth: .infinity, alignment: .leading)
      }

      HStack(alignment: .bottom, spacing: 10) {
        TextField("메시지 보내기", text: $draft, axis: .vertical)
          .font(.body)
          .foregroundStyle(primaryText)
          .lineLimit(1...4)
          .padding(.horizontal, 14)
          .padding(.vertical, 11)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))
          .focused($inputFocused)
          .disabled(!canSend)
          .accessibilityLabel("메시지 입력")

        Button {
          send()
        } label: {
          Image(systemName: "arrow.up.circle.fill")
            .font(.system(size: 31, weight: .semibold))
            .foregroundStyle(sendEnabled ? accent : secondaryText)
            .frame(width: 48, height: 48)
        }
        .disabled(!sendEnabled)
        .accessibilityLabel("메시지 보내기")
      }
    }
    .padding(.horizontal, 14)
    .padding(.top, 10)
    .padding(.bottom, 8)
    .background(background)
    .overlay(alignment: .top) {
      Divider().overlay(elevatedSurface)
    }
  }

  private var loadErrorView: some SwiftUI.View {
    VStack(spacing: 18) {
      DSKitAsset.Bx.transferError.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 150 : 210)
        .accessibilityLabel("대화방 오류 합성 캐릭터")

      VStack(spacing: 8) {
        Text("대화방을 불러오지 못했어요")
          .font(.title2.bold())
          .foregroundStyle(primaryText)
          .multilineTextAlignment(.center)
        Text("대화 내용은 보내지 않았어요. 다시 시도해 주세요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }

      Button("다시 시도") {
        loadState = .content
      }
      .font(.headline)
      .foregroundStyle(background)
      .frame(maxWidth: .infinity, minHeight: 52)
      .background(accent)
      .clipShape(RoundedRectangle(cornerRadius: 8))

      Button("채팅 목록으로") {
        close()
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(primaryText)
      .frame(minHeight: 44)
    }
    .padding(.horizontal, 24)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var canSend: Bool {
    roomAvailable && connectionState == .connected
  }

  private var sendEnabled: Bool {
    canSend && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  private var connectionLabel: String {
    switch connectionState {
    case .connected: return roomAvailable ? "대화 가능" : "대화 종료"
    case .reconnecting: return "연결 확인 중"
    case .disconnected: return "연결 끊김"
    }
  }

  private func send() {
    let body = draft.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !body.isEmpty, canSend else { return }

    let message = Message(
      id: "local-outgoing-\(messages.count + 1)",
      sender: .me,
      content: .text(body),
      time: "오전 11:28",
      delivery: sendShouldFail ? .failed : .delivered
    )
    messages.append(message)

    if !sendShouldFail {
      draft = ""
      inputFocused = false
    }
  }

  private func retry(_ id: String) {
    guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
    messages[index].delivery = .delivered
    draft = ""
  }

  private func scrollToBottom(_ proxy: ScrollViewProxy) {
    DispatchQueue.main.async {
      if let id = messages.last?.id {
        proxy.scrollTo(id, anchor: .bottom)
      } else {
        proxy.scrollTo("conversation-top", anchor: .top)
      }
    }
  }

  private func close() {
    if let onClose {
      onClose()
    } else {
      returnedToList = true
    }
  }

  private func messageAccessibilityLabel(_ message: Message) -> String {
    let sender = message.sender == .me ? "내 합성 메시지" : "\(partnerName)의 합성 메시지"
    let content: String
    switch message.content {
    case let .text(text): content = text
    case let .image(caption): content = "합성 이미지, \(caption)"
    }
    let delivery = message.delivery == .failed ? ", 전송 실패, 재시도 가능" : ""
    return "\(sender), \(content), \(message.time)\(delivery)"
  }

  private static func messages(for step: String) -> [Message] {
    switch step {
    case "history", "safety", "reported", "blocked", "reconnecting", "disconnected":
      return historyMessages
    case "sent":
      return historyMessages + [
        Message(
          id: "outgoing-sent",
          sender: .me,
          content: .text("저는 한강을 천천히 걷는 시간이 좋아요."),
          time: "오전 11:26",
          delivery: .delivered
        ),
        Message(
          id: "incoming-reply",
          sender: .partner,
          content: .text("저도 산책 좋아해요. 전시를 보고 걷는 코스도 좋더라고요."),
          time: "오전 11:27",
          delivery: .delivered
        )
      ]
    case "send-error":
      return historyMessages + [
        Message(
          id: "outgoing-failed",
          sender: .me,
          content: .text("전시 이야기를 조금 더 나눠보고 싶어요."),
          time: "오전 11:28",
          delivery: .failed
        )
      ]
    case "image":
      return historyMessages + [
        Message(
          id: "incoming-image",
          sender: .partner,
          content: .image(caption: "합성 전시 포스터 미리보기"),
          time: "오전 11:25",
          delivery: .delivered
        )
      ]
    case "long":
      return [
        Message(
          id: "incoming-long",
          sender: .partner,
          content: .text("저는 하루를 마무리할 때 휴대폰을 잠시 내려두고 따뜻한 차를 마시면서 오늘 좋았던 일을 하나씩 떠올리는 편이에요. 서로 편한 속도로 천천히 대화를 이어가면 좋겠어요."),
          time: "오전 11:20",
          delivery: .delivered
        ),
        Message(
          id: "outgoing-long",
          sender: .me,
          content: .text("좋은 방법이네요. 저도 산책을 하면서 복잡했던 생각을 정리하면 마음이 조금 가벼워지는 것 같아요."),
          time: "오전 11:23",
          delivery: .delivered
        )
      ]
    default:
      return []
    }
  }

  private static let historyMessages = [
    Message(
      id: "incoming-history-1",
      sender: .partner,
      content: .text("안녕하세요. 오늘의 주제가 편안해서 먼저 인사해요."),
      time: "오전 11:18",
      delivery: .delivered
    ),
    Message(
      id: "outgoing-history-1",
      sender: .me,
      content: .text("반가워요. 저는 조용히 걷는 시간이 가장 편해요."),
      time: "오전 11:20",
      delivery: .delivered
    )
  ]
}
