import DSKit
import SwiftUI

struct UserReportPreviewView: SwiftUI.View {
  private enum Phase {
    case selection
    case confirmation
    case submitted(replayed: Bool)
    case failure
    case rateLimited
    case conflict
  }

  private struct Reason: Identifiable, Hashable {
    let code: String
    let label: String
    let detail: String

    var id: String { code }
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var phase: Phase
  @State private var selectedReason: Reason?
  @State private var showsBlockFlow = false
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

    let preselected = step != "selection"
    _selectedReason = State(initialValue: preselected ? Self.reasons[1] : nil)
    _phase = State(initialValue: Self.phase(for: step))
  }

  var body: some SwiftUI.View {
    Group {
      if showsBlockFlow {
        UserBlockPreviewView(step: "confirm", partnerName: partnerName) {
          showsBlockFlow = false
        }
      } else if returnedToConversation {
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
      .accessibilityLabel("신고 화면 닫기")

      Text("신고하기")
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
    case .selection:
      selectionView
    case .confirmation:
      confirmationView
    case let .submitted(replayed):
      submittedView(replayed: replayed)
    case .failure:
      failureView(
        title: "신고를 접수하지 못했어요",
        message: "선택한 사유와 합성 요청은 유지했어요. 같은 요청으로 다시 시도할 수 있어요.",
        symbol: "exclamationmark.arrow.triangle.2.circlepath"
      )
    case .rateLimited:
      failureView(
        title: "잠시 후 다시 시도해 주세요",
        message: "짧은 시간에 요청이 반복되어 접수하지 않았어요. 선택한 사유는 이 화면에서만 유지돼요.",
        symbol: "clock.badge.exclamationmark"
      )
    case .conflict:
      conflictView
    }
  }

  private var selectionView: some SwiftUI.View {
    VStack(spacing: 0) {
      ScrollViewReader { proxy in
        ScrollView(showsIndicators: false) {
          VStack(alignment: .leading, spacing: 0) {
            Text("")
              .frame(height: 0)
              .id("report-top")

            Text("어떤 문제가 있나요?")
              .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
              .foregroundStyle(primaryText)
              .padding(.top, 12)

            Text("가장 가까운 사유 하나를 선택해 주세요. 접수는 검토 완료나 제재를 뜻하지 않아요.")
              .font(.body)
              .foregroundStyle(secondaryText)
              .fixedSize(horizontal: false, vertical: true)
              .padding(.top, 8)

            VStack(spacing: 0) {
              ForEach(Self.reasons) { reason in
                reasonRow(reason)

                if reason.id != Self.reasons.last?.id {
                  Divider().overlay(elevatedSurface)
                }
              }
            }
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(.top, 22)

            boundaryNotice
              .padding(.top, 18)
          }
          .padding(.horizontal, 20)
          .padding(.bottom, 24)
        }
        .onAppear {
          DispatchQueue.main.async {
            proxy.scrollTo("report-top", anchor: .top)
          }
        }
      }

      primaryButton("계속", enabled: selectedReason != nil) {
        phase = .confirmation
      }
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .background(background)
    }
  }

  private func reasonRow(_ reason: Reason) -> some SwiftUI.View {
    Button {
      selectedReason = reason
    } label: {
      HStack(alignment: .top, spacing: 12) {
        Image(systemName: selectedReason == reason ? "checkmark.circle.fill" : "circle")
          .font(.title3)
          .foregroundStyle(selectedReason == reason ? accent : secondaryText)
          .frame(width: 28, height: 28)

        VStack(alignment: .leading, spacing: 5) {
          Text(reason.label)
            .font(.body.weight(.semibold))
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.leading)
          Text(reason.detail)
            .font(.footnote)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
        }

        Spacer(minLength: 0)
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 14)
      .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(reason.label), \(reason.detail)")
    .accessibilityValue(selectedReason == reason ? "선택됨" : "선택 안 됨")
  }

  private var confirmationView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 22) {
        VStack(alignment: .leading, spacing: 8) {
          Text("신고 내용을 확인해 주세요")
            .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
            .foregroundStyle(primaryText)
          Text("전송 후에는 이 화면에서 취소하거나 사유를 수정할 수 없어요.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }

        VStack(alignment: .leading, spacing: 16) {
          summaryRow(title: "대상", value: partnerName)
          summaryRow(title: "사유", value: selectedReason?.label ?? "선택되지 않음")
        }
        .padding(18)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))

        Label(
          "신고만 접수합니다. 차단은 별도의 선택이며 자동으로 실행되지 않아요.",
          systemImage: "person.crop.circle.badge.exclamationmark"
        )
        .font(.body.weight(.semibold))
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .background(accent.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 8))

        boundaryNotice

        primaryButton("신고 접수하기", enabled: selectedReason != nil) {
          phase = .submitted(replayed: false)
        }

        Button("사유 다시 선택") {
          phase = .selection
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 44)
      }
      .padding(.horizontal, 20)
      .padding(.top, 14)
      .padding(.bottom, 28)
    }
  }

  private func submittedView(replayed: Bool) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 22) {
        DSKitAsset.Bx.firstChoice.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 140 : 200)
          .accessibilityLabel("신고 접수 합성 캐릭터")

        VStack(spacing: 9) {
          Text(replayed ? "이미 접수된 신고예요" : "신고가 접수됐어요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text(
            replayed
              ? "같은 합성 요청을 다시 보냈으며 새 신고를 중복 생성하지 않았어요."
              : "운영 검토 대상으로 접수된 상태이며, 검토 결과나 제재를 뜻하지 않아요."
          )
          .font(.body)
          .foregroundStyle(secondaryText)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
        }

        VStack(alignment: .leading, spacing: 12) {
          summaryRow(title: "접수 상태", value: replayed ? "REPLAYED · 합성" : "CREATED · 합성")
          summaryRow(title: "신고 사유", value: selectedReason?.label ?? "허위 프로필")
          summaryRow(title: "차단 상태", value: "실행하지 않음")
        }
        .padding(18)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))

        Label(
          "영수증과 요청 식별자는 화면 검증용이며 저장하거나 전송하지 않았어요.",
          systemImage: "lock.shield"
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)

        primaryButton("대화로 돌아가기", enabled: true) {
          close()
        }

        Button("이 상대 별도로 차단하기") {
          showsBlockFlow = true
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(primaryText)
        .frame(maxWidth: .infinity, minHeight: 44)
      }
      .padding(.horizontal, 24)
      .padding(.top, 32)
      .padding(.bottom, 28)
    }
  }

  private func failureView(title: String, message: String, symbol: String) -> some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(spacing: 20) {
        Image(systemName: symbol)
          .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 54 : 68))
          .foregroundStyle(accent)
          .frame(width: 88, height: 88)

        VStack(spacing: 9) {
          Text(title)
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text(message)
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        if let selectedReason {
          summaryRow(title: "유지된 사유", value: selectedReason.label)
            .padding(18)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }

        primaryButton("같은 요청으로 다시 시도", enabled: true) {
          phase = .submitted(replayed: false)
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
          Text("요청 내용을 다시 선택해 주세요")
            .font(.title2.bold())
            .foregroundStyle(primaryText)
            .multilineTextAlignment(.center)
          Text("같은 재시도 식별자에 다른 사유가 연결되어 접수하지 않았어요. 새 합성 요청으로 시작합니다.")
            .font(.body)
            .foregroundStyle(secondaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        primaryButton("사유 다시 선택", enabled: true) {
          selectedReason = nil
          phase = .selection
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
      Label("신고 데이터 경계", systemImage: "lock.shield")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(primaryText)
      Text("이 화면은 고정 사유 코드만 사용하며 자유 입력, 실제 회원 ID, 대화 원문, 이미지 파일을 수집하지 않아요.")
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

  private func close() {
    if let onClose {
      onClose()
    } else {
      returnedToConversation = true
    }
  }

  private static func phase(for step: String) -> Phase {
    switch step {
    case "selected", "confirm": return .confirmation
    case "success": return .submitted(replayed: false)
    case "replayed": return .submitted(replayed: true)
    case "failure": return .failure
    case "rate-limited": return .rateLimited
    case "conflict": return .conflict
    default: return .selection
    }
  }

  private static let reasons = [
    Reason(
      code: "v1:OFFENSIVE_PHOTO",
      label: "불쾌한 사진",
      detail: "원치 않는 선정적이거나 불편한 사진이 있어요."
    ),
    Reason(
      code: "v1:MISLEADING_PROFILE",
      label: "허위 프로필",
      detail: "프로필 정보가 사실과 다르거나 오해를 유도해요."
    ),
    Reason(
      code: "v1:IMPERSONATION",
      label: "사진 도용",
      detail: "다른 사람의 사진이나 신원을 사용한 것으로 보여요."
    ),
    Reason(
      code: "v1:HARASSMENT_OR_ABUSE",
      label: "욕설 및 비방",
      detail: "모욕, 괴롭힘, 위협적인 말이나 행동이 있었어요."
    ),
    Reason(
      code: "v1:NON_CONSENSUAL_OR_ILLEGAL_CONTENT",
      label: "불법 촬영물 공유",
      detail: "동의 없이 촬영·공유됐거나 불법이 의심되는 콘텐츠예요."
    )
  ]
}
