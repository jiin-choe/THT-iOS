import DSKit
import SwiftUI

struct UserBlockPreviewView: SwiftUI.View {
  private enum Phase {
    case confirmation
    case submitted(Status)
    case failure
    case conflict
  }

  private enum Status: String {
    case created = "CREATED"
    case replayed = "REPLAYED"
    case alreadyBlocked = "ALREADY_BLOCKED"
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var phase: Phase
  @State private var acknowledged: Bool
  @State private var returnedToConversation = false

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
    _phase = State(initialValue: Self.phase(for: step))
    _acknowledged = State(initialValue: step == "ready")
  }

  var body: some SwiftUI.View {
    Group {
      if returnedToConversation {
        FirstConversationPreviewView(step: "history", partnerName: partnerName)
      } else {
        VStack(spacing: 0) {
          header
          content
        }
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var header: some SwiftUI.View {
    HStack(spacing: 8) {
      Button {
        close()
      } label: {
        Image(systemName: "xmark")
          .font(.headline)
          .foregroundStyle(primaryText)
          .frame(width: 48, height: 48)
      }
      .accessibilityLabel("차단 화면 닫기")

      Text("차단하기")
        .font(.headline)
        .foregroundStyle(primaryText)

      Spacer(minLength: 0)

      if !dynamicTypeSize.isAccessibilitySize {
        Text("합성 미리보기")
          .font(.caption)
          .foregroundStyle(secondaryText)
      }
    }
    .padding(.horizontal, 8)
    .padding(.vertical, 4)
    .background(background)
  }

  @ViewBuilder
  private var content: some SwiftUI.View {
    switch phase {
    case .confirmation:
      confirmationView
    case let .submitted(status):
      submittedView(status)
    case .failure:
      failureView
    case .conflict:
      conflictView
    }
  }

  private var confirmationView: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 22) {
          Text("")
            .frame(height: 0)
            .id("block-top")

          VStack(alignment: .leading, spacing: 8) {
            Text("\(partnerName)님을 차단할까요?")
              .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
              .foregroundStyle(primaryText)
              .fixedSize(horizontal: false, vertical: true)
            Text("차단은 신고와 다른 안전 행동이며, 현재 앱에서는 직접 되돌릴 수 없어요.")
              .font(.body)
              .foregroundStyle(secondaryText)
              .fixedSize(horizontal: false, vertical: true)
          }

          VStack(spacing: 0) {
            consequenceRow(
              symbol: "person.crop.circle.badge.xmark",
              title: "추천에서 서로 보이지 않게 돼요",
              detail: "차단 관계 어느 쪽에서도 이후 추천 후보에서 제외돼요."
            )
            Divider().overlay(elevatedSurface)
            consequenceRow(
              symbol: "bubble.left.and.bubble.right.fill",
              title: "진행 중인 대화가 종료돼요",
              detail: "현재 활성 채팅 멤버십이 종료되어 메시지를 이어갈 수 없어요."
            )
            Divider().overlay(elevatedSurface)
            consequenceRow(
              symbol: "exclamationmark.shield",
              title: "신고는 자동 접수되지 않아요",
              detail: "검토가 필요하면 신고 사유를 별도로 선택해야 해요."
            )
          }
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))

          Button {
            acknowledged.toggle()
          } label: {
            HStack(alignment: .top, spacing: 12) {
              Image(systemName: acknowledged ? "checkmark.square.fill" : "square")
                .font(.title3)
                .foregroundStyle(acknowledged ? accent : secondaryText)
                .frame(width: 28, height: 28)

              Text("차단 후에는 이 대화를 이어갈 수 없으며 현재 앱에서 직접 해제할 수 없음을 확인했어요.")
                .font(.body.weight(.semibold))
                .foregroundStyle(primaryText)
                .fixedSize(horizontal: false, vertical: true)

              Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(accent.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 8))
          }
          .buttonStyle(.plain)
          .accessibilityLabel("차단 결과 확인")
          .accessibilityValue(acknowledged ? "확인함" : "확인하지 않음")

          boundaryNotice

          primaryButton("차단하기", enabled: acknowledged) {
            phase = .submitted(.created)
          }

          Button("취소") {
            close()
          }
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(primaryText)
          .frame(maxWidth: .infinity, minHeight: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 30)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("block-top", anchor: .top)
        }
      }
    }
  }

  private func consequenceRow(symbol: String, title: String, detail: String) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 13) {
      Image(systemName: symbol)
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 28, height: 28)

      VStack(alignment: .leading, spacing: 5) {
        Text(title)
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
        Text(detail)
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }

      Spacer(minLength: 0)
    }
    .padding(16)
    .accessibilityElement(children: .combine)
  }

  private func submittedView(_ status: Status) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 22) {
        DSKitAsset.Bx.noMudy.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 140 : 200)
          .accessibilityLabel("차단 완료 합성 캐릭터")

        VStack(spacing: 9) {
          Text(submittedTitle(status))
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text(submittedMessage(status))
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        VStack(alignment: .leading, spacing: 12) {
          summaryRow(title: "처리 상태", value: "\(status.rawValue) · 합성")
          summaryRow(title: "추천 노출", value: "숨김 미리보기")
          summaryRow(title: "활성 대화", value: "종료 미리보기")
          summaryRow(title: "신고 상태", value: "접수하지 않음")
        }
        .padding(18)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))

        Label(
          "실제 차단, 채팅 종료, 영수증 저장, 상대 상태 변경은 실행하지 않았어요.",
          systemImage: "lock.shield"
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)

        primaryButton("채팅 목록으로 돌아가기", enabled: true) {
          close()
        }
      }
      .padding(.horizontal, 24)
      .padding(.top, 32)
      .padding(.bottom, 28)
    }
  }

  private var failureView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 20) {
        Image(systemName: "exclamationmark.arrow.triangle.2.circlepath")
          .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 54 : 68))
          .foregroundStyle(accent)
          .frame(width: 88, height: 88)

        VStack(spacing: 9) {
          Text("차단을 완료하지 못했어요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text("합성 요청과 확인 상태는 유지했어요. 같은 요청으로 다시 시도할 수 있어요.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        primaryButton("같은 요청으로 다시 시도", enabled: true) {
          phase = .submitted(.created)
        }

        Button("취소") {
          close()
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .frame(minHeight: 44)
      }
      .padding(.horizontal, 24)
      .padding(.top, 42)
      .padding(.bottom, 28)
    }
  }

  private var conflictView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 20) {
        Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")
          .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 54 : 68))
          .foregroundStyle(accent)
          .frame(width: 88, height: 88)

        VStack(spacing: 9) {
          Text("차단 대상을 다시 확인해 주세요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text("같은 재시도 식별자가 다른 대상에 사용되어 처리하지 않았어요. 새 합성 요청으로 다시 확인합니다.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        primaryButton("차단 내용 다시 확인", enabled: true) {
          acknowledged = false
          phase = .confirmation
        }

        Button("취소") {
          close()
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .frame(minHeight: 44)
      }
      .padding(.horizontal, 24)
      .padding(.top, 42)
      .padding(.bottom, 28)
    }
  }

  private var boundaryNotice: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 9) {
      Label("차단 데이터 경계", systemImage: "lock.shield")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(primaryText)
      Text("합성 대상과 요청 상태만 메모리에 두며 실제 회원 ID, 채팅, 추천, 차단 기록을 읽거나 변경하지 않아요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(16)
    .background(elevatedSurface.opacity(0.65))
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func summaryRow(title: String, value: String) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 4) {
          Text(title)
            .font(.caption)
            .foregroundStyle(secondaryText)
          Text(value)
            .font(.body.weight(.semibold))
            .foregroundStyle(primaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      } else {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
          Text(title)
            .font(.subheadline)
            .foregroundStyle(secondaryText)
          Spacer(minLength: 8)
          Text(value)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.trailing)
        }
      }
    }
  }

  private func primaryButton(
    _ title: String,
    enabled: Bool,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    Button(action: action) {
      Text(title)
        .font(.headline)
        .foregroundStyle(enabled ? background : secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .frame(
          maxWidth: .infinity,
          minHeight: dynamicTypeSize.isAccessibilitySize ? 72 : 52
        )
        .background(enabled ? accent : surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .disabled(!enabled)
  }

  private func submittedTitle(_ status: Status) -> String {
    switch status {
    case .created: return "차단이 완료됐어요"
    case .replayed: return "같은 차단 요청을 확인했어요"
    case .alreadyBlocked: return "이미 차단된 상대예요"
    }
  }

  private func submittedMessage(_ status: Status) -> String {
    switch status {
    case .created:
      return "추천 노출이 숨겨지고 활성 대화가 종료되는 상태를 합성으로 확인했어요."
    case .replayed:
      return "같은 합성 요청을 다시 보내 새 차단이나 채팅 종료를 중복 생성하지 않았어요."
    case .alreadyBlocked:
      return "새 요청 식별자를 사용했지만 같은 상대의 기존 합성 차단 상태를 반환했어요."
    }
  }

  private func close() {
    if let onClose {
      onClose()
    } else {
      returnedToConversation = true
    }
  }

  private static func phase(for step: String) -> Phase {
    switch step {
    case "success": return .submitted(.created)
    case "replayed": return .submitted(.replayed)
    case "already-blocked": return .submitted(.alreadyBlocked)
    case "failure": return .failure
    case "conflict": return .conflict
    default: return .confirmation
    }
  }
}
