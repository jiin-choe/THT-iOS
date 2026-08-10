import DSKit
import SwiftUI

struct LiveConversationPreviewView: SwiftUI.View {
  private enum SessionState: Equatable {
    case lobby
    case live
    case extensionDecision
    case extended
    case ended
  }

  private enum Sender: Equatable {
    case selfMember
    case counterpart
    case system
  }

  private struct Message: Identifiable {
    let id: String
    let sender: Sender
    let text: String
  }

  private struct SafetyReason: Identifiable, Equatable {
    let id: String
    let title: String
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var sessionState: SessionState
  @State private var messages: [Message]
  @State private var draft = ""
  @State private var showsEntryError: Bool
  @State private var showsRecoverableError = false
  @State private var showsSafetySheet: Bool
  @State private var selectedSafetyReason: SafetyReason?
  @State private var returnedToEvent = false
  @State private var showsFeedback: Bool
  @State private var terminalTitle = "오늘 대화를 마쳤어요."
  @State private var terminalBody = "대화 내용은 이 합성 미리보기에만 있으며 저장되지 않아요."

  private static let safetyReasons = [
    SafetyReason(id: "UNWANTED_CONTACT", title: "원치 않는 연락 요구"),
    SafetyReason(id: "HARASSMENT", title: "불쾌하거나 위협적인 표현"),
    SafetyReason(id: "IMPERSONATION", title: "신원 오인 또는 사칭 우려"),
    SafetyReason(id: "OTHER_SAFETY", title: "그 밖의 안전 우려")
  ]

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)
  private let feedbackInitialStep: String

  init(step: String) {
    feedbackInitialStep = step.hasPrefix("feedback") ? step : "feedback"
    let initialState: SessionState
    switch step {
    case "lobby": initialState = .lobby
    case "extension": initialState = .extensionDecision
    case "extended": initialState = .extended
    case "ended", "reported", "feedback", "feedback-ready", "feedback-submitted", "feedback-skipped", "feedback-error":
      initialState = .ended
    default: initialState = .live
    }

    var initialMessages = [
      Message(
        id: "system-intro",
        sender: .system,
        text: "서로의 개인정보를 묻기보다 오늘의 질문부터 시작해보세요."
      ),
      Message(
        id: "counterpart-1",
        sender: .counterpart,
        text: "저는 서로 질문이 자연스럽게 이어질 때 시간이 금방 가는 것 같아요."
      )
    ]
    if step == "message" || step == "extension" || step == "extended" || step == "ended" {
      initialMessages.append(
        Message(
          id: "self-1",
          sender: .selfMember,
          text: "저도요. 편하게 웃을 수 있는 대화가 오래 기억에 남아요."
        )
      )
    }

    _sessionState = State(initialValue: initialState)
    _messages = State(initialValue: initialMessages)
    _draft = State(initialValue: step == "send-error" ? "입력한 합성 메시지" : "")
    _showsEntryError = State(initialValue: step == "entry-error")
    _showsRecoverableError = State(initialValue: step == "send-error")
    _showsSafetySheet = State(initialValue: step == "safety")
    _selectedSafetyReason = State(initialValue: step == "safety" ? Self.safetyReasons[0] : nil)
    _showsFeedback = State(initialValue: step.hasPrefix("feedback"))
    if step == "reported" {
      _terminalTitle = State(initialValue: "신고 접수 미리보기")
      _terminalBody = State(initialValue: "접수는 검토 완료를 뜻하지 않아요. 실제 신고는 실행되지 않았습니다.")
    }
  }

  var body: some SwiftUI.View {
    Group {
      if showsFeedback {
        ConversationFeedbackPreviewView(step: feedbackInitialStep) {
          showsFeedback = false
        }
      } else if returnedToEvent {
        EventDiscoveryPreviewView(step: "joined")
      } else if showsEntryError {
        entryErrorView
      } else if sessionState == .ended {
        terminalView
      } else {
        conversationView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
    .sheet(isPresented: $showsSafetySheet) {
      safetySheet
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(8)
    }
  }

  private var conversationView: some SwiftUI.View {
    VStack(spacing: 0) {
      conversationHeader

      if showsRecoverableError {
        HStack(spacing: 10) {
          Image(systemName: "exclamationmark.circle")
          Text("메시지를 보내지 못했어요. 입력 내용은 그대로 유지했어요.")
            .frame(maxWidth: .infinity, alignment: .leading)
          Button("다시 시도") {
            showsRecoverableError = false
          }
          .foregroundStyle(accent)
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(Color.red.opacity(0.82))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.red.opacity(0.08))
      }

      promptPanel

      ScrollViewReader { proxy in
        ScrollView(showsIndicators: false) {
          LazyVStack(spacing: 10) {
            ForEach(messages) { message in
              messageBubble(message)
                .id(message.id)
            }
          }
          .padding(16)
        }
        .onChange(of: messages.count) { _, _ in
          guard let last = messages.last else { return }
          withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(last.id, anchor: .bottom)
          }
        }
      }

      conversationComposer
    }
  }

  private var conversationHeader: some SwiftUI.View {
    VStack(spacing: 6) {
      HStack {
        Button {
          endSession(
            title: "대화 화면을 닫았어요.",
            body: "상대방의 상태는 표시하지 않아요. 실제 세션 변경은 실행되지 않았습니다."
          )
        } label: {
          Image(systemName: "xmark")
            .font(.headline)
            .frame(width: 48, height: 48)
        }
        .foregroundStyle(primaryText)
        .accessibilityLabel("대화 닫기")

        Spacer()

        Button {
          showsSafetySheet = true
        } label: {
          Image(systemName: "shield.lefthalf.filled")
            .font(.headline)
            .frame(width: 48, height: 48)
        }
        .foregroundStyle(accent)
        .accessibilityLabel("안전 메뉴")
      }

      Text("합성 상대 A와 대화")
        .font(.headline)
        .foregroundStyle(primaryText)
        .lineLimit(2)
        .multilineTextAlignment(.center)

      Text(sessionStatusTitle)
        .font(.caption.weight(.semibold))
        .foregroundStyle(secondaryText)
    }
    .padding(.horizontal, 8)
    .padding(.bottom, 8)
  }

  private var promptPanel: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 8) {
            promptLabel
            countdownLabel
          }
        } else {
          HStack {
            promptLabel
            Spacer()
            countdownLabel
          }
        }
      }

      Text("처음 만난 사람과 오래 이야기하게 되는 순간은 언제인가요?")
        .font(.headline)
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)

      Text(sessionStatusCopy)
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(16)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .padding(.horizontal, 16)
  }

  private var promptLabel: some SwiftUI.View {
    Label("오늘의 질문", systemImage: "sparkles")
      .font(.caption.weight(.semibold))
      .foregroundStyle(accent)
  }

  private var countdownLabel: some SwiftUI.View {
    Label(remainingTime, systemImage: "timer")
      .font(.subheadline.bold())
      .foregroundStyle(primaryText)
      .accessibilityLabel("남은 시간 \(remainingTime)")
  }

  @ViewBuilder
  private var conversationComposer: some SwiftUI.View {
    if sessionState == .extensionDecision {
      extensionDecisionBar
    } else if sessionState == .lobby {
      VStack(spacing: 8) {
        Label("입장이 열리면 이 화면에서 확인할 수 있어요", systemImage: "clock")
          .font(.headline)
          .foregroundStyle(secondaryText)
          .frame(maxWidth: .infinity, minHeight: 56)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))
        Text("합성 미리보기 · 서버 연결 없음")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }
      .padding(12)
      .background(background)
    } else {
      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(spacing: 8) {
            messageField
            sendButton
          }
        } else {
          HStack(alignment: .bottom, spacing: 8) {
            messageField
            sendButton
          }
        }
      }
      .padding(12)
      .background(surface)
    }
  }

  private var messageField: some SwiftUI.View {
    TextField("메시지 입력", text: $draft, axis: .vertical)
      .lineLimit(1...4)
      .textFieldStyle(.plain)
      .foregroundStyle(primaryText)
      .padding(.horizontal, 14)
      .frame(maxWidth: .infinity, minHeight: 52)
      .background(elevatedSurface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
      .onChange(of: draft) { _, value in
        if value.count > 500 {
          draft = String(value.prefix(500))
        }
      }
  }

  private var sendButton: some SwiftUI.View {
    Button {
      sendPreviewMessage()
    } label: {
      Image(systemName: "paperplane.fill")
        .font(.headline)
        .foregroundStyle(background)
        .frame(minWidth: 56, minHeight: 52)
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : nil)
        .background(accent)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.36 : 1)
    .accessibilityLabel("메시지 보내기")
  }

  private var extensionDecisionBar: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 12) {
      Text("대화를 10분 더 이어갈까요?")
        .font(.headline)
        .foregroundStyle(primaryText)
      Text("내 선택만 전송되며 상대방의 선택은 결과가 정해지기 전까지 표시하지 않아요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)

      Group {
        if dynamicTypeSize.isAccessibilitySize {
          VStack(spacing: 8) {
            finishButton
            extendButton
          }
        } else {
          HStack(spacing: 10) {
            finishButton
            extendButton
          }
        }
      }
    }
    .padding(16)
    .background(surface)
  }

  private var finishButton: some SwiftUI.View {
    Button("여기까지") {
      endSession(
        title: "오늘 대화를 마쳤어요.",
        body: "상대방의 선택은 표시하지 않아요. 실제 세션 변경은 실행되지 않았습니다."
      )
    }
    .buttonStyle(ConversationSecondaryButtonStyle(foreground: primaryText, background: elevatedSurface))
  }

  private var extendButton: some SwiftUI.View {
    Button("10분 더 대화") {
      sessionState = .extended
      messages.append(
        Message(id: "system-extended", sender: .system, text: "대화 시간이 10분 연장된 합성 상태예요.")
      )
    }
    .buttonStyle(ConversationPrimaryButtonStyle(accent: accent, foreground: background))
  }

  private func messageBubble(_ message: Message) -> some SwiftUI.View {
    HStack {
      if message.sender == .selfMember {
        Spacer(minLength: 42)
      }

      Text(message.text)
        .font(.body)
        .foregroundStyle(message.sender == .selfMember ? background : primaryText)
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(messageBackground(message.sender))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .frame(
          maxWidth: message.sender == .system ? .infinity : 300,
          alignment: message.sender == .selfMember ? .trailing : .leading
        )
        .accessibilityLabel(messageAccessibilityLabel(message))

      if message.sender != .selfMember {
        Spacer(minLength: message.sender == .system ? 0 : 42)
      }
    }
  }

  private var entryErrorView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        HStack {
          Text("FALLING")
            .font(.caption.bold())
            .foregroundStyle(accent)
          Spacer()
          Button {
            showsSafetySheet = true
          } label: {
            Image(systemName: "shield.lefthalf.filled")
              .font(.headline)
              .foregroundStyle(accent)
              .frame(width: 48, height: 48)
          }
          .accessibilityLabel("안전 메뉴")
        }
        .frame(minHeight: 48)

        DSKitAsset.Bx.transferError.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 180 : 240)
          .accessibilityHidden(true)
          .padding(.top, 30)

        Text("대화방에 입장하지 못했어요.")
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 28)

        Text("참여 상태와 세션 입장 가능 여부를 다시 확인할 수 있어요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 120)
    }
    .safeAreaInset(edge: .bottom) {
      Button("다시 시도") {
        showsEntryError = false
        sessionState = .live
      }
      .buttonStyle(ConversationPrimaryButtonStyle(accent: accent, foreground: background))
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .background(background)
    }
  }

  private var terminalView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        Text("FALLING")
          .font(.caption.bold())
          .foregroundStyle(accent)
          .frame(minHeight: 48)

        DSKitAsset.Bx.meetAll.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 170 : 220)
          .accessibilityHidden(true)
          .padding(.top, 24)

        Text(terminalTitle)
          .font(.largeTitle.bold())
          .foregroundStyle(primaryText)
          .padding(.top, 24)

        Text(terminalBody)
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)

        Label("합성 미리보기 · 실제 메시지, 신고, 차단 기록 없음", systemImage: "lock.shield")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 26)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 120)
    }
    .safeAreaInset(edge: .bottom) {
      VStack(spacing: 8) {
        Button("비공개 피드백 남기기") {
          showsFeedback = true
        }
        .buttonStyle(ConversationPrimaryButtonStyle(accent: accent, foreground: background))

        Button("이벤트로 돌아가기") {
          returnedToEvent = true
        }
        .font(.headline)
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 48)
      }
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .background(background)
    }
  }

  private var safetySheet: some SwiftUI.View {
    NavigationStack {
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
          Text("신고나 차단은 대화를 즉시 종료할 수 있어요. 접수는 검토 완료를 뜻하지 않아요.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)

          Text("이유 선택")
            .font(.headline)
            .foregroundStyle(primaryText)
            .padding(.top, 24)
            .padding(.bottom, 10)

          VStack(spacing: 8) {
            ForEach(Self.safetyReasons) { reason in
              Button {
                selectedSafetyReason = reason
              } label: {
                HStack(spacing: 12) {
                  Image(systemName: selectedSafetyReason == reason ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selectedSafetyReason == reason ? accent : secondaryText)
                  Text(reason.title)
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
              .accessibilityValue(selectedSafetyReason == reason ? "선택됨" : "선택 안 됨")
            }
          }

          Button("신고하고 종료") {
            completeSafetyPreview(
              title: "신고 접수 미리보기",
              body: "접수는 검토 완료를 뜻하지 않아요. 실제 신고는 실행되지 않았습니다."
            )
          }
          .buttonStyle(ConversationDangerButtonStyle())
          .disabled(selectedSafetyReason == nil)
          .opacity(selectedSafetyReason == nil ? 0.4 : 1)
          .padding(.top, 24)

          Button("차단하고 종료") {
            completeSafetyPreview(
              title: "차단 처리 미리보기",
              body: "실제 차단이나 메시지 전달 중지는 실행되지 않았습니다."
            )
          }
          .buttonStyle(ConversationSecondaryButtonStyle(foreground: Color.red.opacity(0.82), background: surface))
          .disabled(selectedSafetyReason == nil)
          .opacity(selectedSafetyReason == nil ? 0.4 : 1)
          .padding(.top, 8)

          Button("신고·차단 없이 나가기") {
            completeSafetyPreview(
              title: "대화에서 나왔어요.",
              body: "상대방의 상태는 표시하지 않아요. 실제 세션 변경은 실행되지 않았습니다."
            )
          }
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(maxWidth: .infinity, minHeight: 52)
          .padding(.top, 8)
        }
        .padding(20)
      }
      .background(background.ignoresSafeArea())
      .navigationTitle("안전 메뉴")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("취소") {
            showsSafetySheet = false
          }
        }
      }
    }
    .preferredColorScheme(.dark)
  }

  private var sessionStatusTitle: String {
    switch sessionState {
    case .lobby: return "입장 대기"
    case .live: return "진행 중"
    case .extensionDecision: return "연장 선택"
    case .extended: return "연장된 대화"
    case .ended: return "종료"
    }
  }

  private var sessionStatusCopy: String {
    switch sessionState {
    case .lobby: return "입장이 열리기 전에는 메시지를 보낼 수 없어요."
    case .extensionDecision: return "내 선택만 전달되며 상대방의 선택은 공개하지 않아요."
    case .extended: return "대화가 10분 연장된 합성 상태예요."
    case .live: return "서로의 이야기에 천천히 답해보세요."
    case .ended: return "대화가 종료되었어요."
    }
  }

  private var remainingTime: String {
    switch sessionState {
    case .lobby: return "대기 중"
    case .extensionDecision: return "00:30"
    case .extended: return "10:00"
    case .live: return "08:42"
    case .ended: return "00:00"
    }
  }

  private func messageBackground(_ sender: Sender) -> Color {
    switch sender {
    case .selfMember: return accent
    case .counterpart: return elevatedSurface
    case .system: return surface
    }
  }

  private func messageAccessibilityLabel(_ message: Message) -> String {
    let source: String
    switch message.sender {
    case .selfMember: source = "내 메시지"
    case .counterpart: source = "합성 상대 메시지"
    case .system: source = "안내"
    }
    return "\(source), \(message.text)"
  }

  private func sendPreviewMessage() {
    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return }
    messages.append(Message(id: "self-\(messages.count)", sender: .selfMember, text: text))
    messages.append(
      Message(
        id: "counterpart-\(messages.count)",
        sender: .counterpart,
        text: "그 말이 인상적이에요. 어떤 순간이 가장 먼저 떠오르나요?"
      )
    )
    draft = ""
  }

  private func endSession(title: String, body: String) {
    terminalTitle = title
    terminalBody = body
    sessionState = .ended
  }

  private func completeSafetyPreview(title: String, body: String) {
    showsSafetySheet = false
    endSession(title: title, body: body)
  }
}

private struct ConversationPrimaryButtonStyle: SwiftUI.ButtonStyle {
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

private struct ConversationSecondaryButtonStyle: SwiftUI.ButtonStyle {
  let foreground: Color
  let background: Color

  func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some SwiftUI.View {
    configuration.label
      .font(.headline)
      .foregroundStyle(foreground)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(background.opacity(configuration.isPressed ? 0.78 : 1))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }
}

private struct ConversationDangerButtonStyle: SwiftUI.ButtonStyle {
  func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some SwiftUI.View {
    configuration.label
      .font(.headline)
      .foregroundStyle(Color.white)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(Color.red.opacity(configuration.isPressed ? 0.56 : 0.72))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }
}
