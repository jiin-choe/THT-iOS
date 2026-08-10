import DSKit
import SwiftUI

struct DateSafetyPreviewView: SwiftUI.View {
  private enum PlanState: String {
    case empty
    case draft
    case inviteReady
    case acknowledged
    case active
    case extended
    case checkedIn
    case canceled
    case expired
    case error
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @State private var state: PlanState
  @State private var showsRecoveredNotice = false

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  init(step: String) {
    let initialState: PlanState
    switch step {
    case "draft": initialState = .draft
    case "invite-ready": initialState = .inviteReady
    case "acknowledged": initialState = .acknowledged
    case "active": initialState = .active
    case "extended": initialState = .extended
    case "checked-in": initialState = .checkedIn
    case "canceled": initialState = .canceled
    case "expired": initialState = .expired
    case "error": initialState = .error
    default: initialState = .empty
    }
    _state = State(initialValue: initialState)
  }

  var body: some SwiftUI.View {
    Group {
      switch state {
      case .empty:
        emptyView
      case .error:
        errorView
      default:
        planView
      }
    }
    .background(background.ignoresSafeArea())
    .tint(accent)
    .preferredColorScheme(.dark)
  }

  private var emptyView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader

        Label("선택 기능", systemImage: "checkmark.shield")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(accent)
          .padding(.top, 26)

        Text("약속 뒤, 내가 직접\n안전을 확인해요.")
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        Text("신뢰하는 사람에게 보여줄 최소 정보만 준비하고, 돌아온 뒤 직접 체크인하는 합성 미리보기예요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)

        DSKitAsset.Bx.firstChoice.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 120 : 210)
          .accessibilityHidden(true)
          .padding(.top, 22)

        boundaryCard
          .padding(.top, 18)

        Button("합성 계획 만들기") {
          showsRecoveredNotice = false
          state = .draft
        }
        .buttonStyle(DateSafetyPrimaryButtonStyle(accent: accent, foreground: background))
        .padding(.top, 24)

        Text("사용하지 않아도 추천, 채팅, 신고, 계정 이용에 영향이 없어요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 28)
    }
  }

  private var boundaryCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 16) {
      boundaryRow(symbol: "person.crop.circle.badge.xmark", text: "연락처나 수신자 정보를 받지 않아요")
      boundaryRow(symbol: "location.slash", text: "정확한 주소나 실시간 위치를 저장하지 않아요")
      boundaryRow(symbol: "paperplane", text: "메시지·알림·긴급 신고를 실제로 보내지 않아요")
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func boundaryRow(symbol: String, text: String) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: symbol)
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 24)
      Text(text)
        .font(.body)
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var planView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        planHeader

        if showsRecoveredNotice {
          Label("합성 상태를 다시 불러왔어요.", systemImage: "checkmark.circle")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(accent)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(accent.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(.top, 16)
        }

        Text(stateTitle)
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 22)

        Text(stateBody)
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)

        planDetailsCard
          .padding(.top, 22)

        if state == .draft || state == .inviteReady {
          disclosureCard
            .padding(.top, 14)
        }

        if state == .active || state == .extended {
          activeNotice
            .padding(.top, 14)
        }

        actionGroup
          .padding(.top, 24)

        Label(
          "합성 미리보기 · 실제 연락처, 위치, 발송, 긴급 조치 없음",
          systemImage: "lock.shield"
        )
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 18)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 30)
    }
  }

  private var brandHeader: some SwiftUI.View {
    HStack {
      Text("FALLING")
        .font(.caption.bold())
        .foregroundStyle(accent)
      Spacer()
      Image(systemName: "checkmark.shield")
        .font(.headline)
        .foregroundStyle(accent)
        .accessibilityHidden(true)
    }
    .frame(minHeight: 48)
  }

  private var planHeader: some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 6) {
          Text("DATE SAFETY")
            .font(.caption.bold())
            .foregroundStyle(accent)
          statusPill
        }
      } else {
        HStack {
          Text("DATE SAFETY")
            .font(.caption.bold())
            .foregroundStyle(accent)
          Spacer()
          statusPill
        }
      }
    }
    .frame(minHeight: 48)
  }

  private var statusPill: some SwiftUI.View {
    Label(stateLabel, systemImage: stateSymbol)
      .font(.caption.weight(.semibold))
      .foregroundStyle(state == .canceled || state == .expired ? secondaryText : accent)
      .padding(.horizontal, 10)
      .padding(.vertical, 7)
      .background(
        state == .canceled || state == .expired
          ? elevatedSurface.opacity(0.45)
          : accent.opacity(0.12)
      )
      .clipShape(RoundedRectangle(cornerRadius: 4))
      .fixedSize(horizontal: false, vertical: true)
  }

  private var planDetailsCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      Text("합성 약속 계획")
        .font(.title3.bold())
        .foregroundStyle(primaryText)

      Text("프로필 지역에서 자동으로 가져오지 않았어요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 6)

      Divider()
        .overlay(elevatedSurface)
        .padding(.vertical, 18)

      VStack(alignment: .leading, spacing: 14) {
        metadataRow(symbol: "map", title: "지역", value: "서울 마포구 · 직접 선택")
        metadataRow(symbol: "cup.and.saucer", title: "장소 유형", value: "카페 · 정확한 주소 없음")
        metadataRow(symbol: "calendar", title: "시작", value: "8월 12일 수요일 · 오후 7:00")
        metadataRow(
          symbol: "checkmark.circle",
          title: "확인 예정",
          value: state == .extended ? "오후 10:00 · 1시간 연장" : "오후 9:00"
        )
        metadataRow(symbol: "globe.asia.australia", title: "시간대", value: "Asia/Seoul")
      }
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func metadataRow(symbol: String, title: String, value: String) -> some SwiftUI.View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 5) {
          metadataLabel(symbol: symbol, title: title)
          Text(value)
            .font(.body.weight(.semibold))
            .foregroundStyle(primaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
      } else {
        HStack(alignment: .top, spacing: 12) {
          metadataLabel(symbol: symbol, title: title)
            .frame(width: 86, alignment: .leading)
          Text(value)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
  }

  private func metadataLabel(symbol: String, title: String) -> some SwiftUI.View {
    Label(title, systemImage: symbol)
      .font(.subheadline)
      .foregroundStyle(secondaryText)
  }

  private var disclosureCard: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 12) {
      Label("링크로 보이는 정보", systemImage: "eye")
        .font(.headline)
        .foregroundStyle(primaryText)

      Text("거친 지역, 공공장소 유형, 시작·확인 시간, 현재 계획 상태만 보여요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)

      Divider().overlay(elevatedSurface)

      Text("누구든 링크를 열 수 있지만 Falling은 받은 사람의 신원을 확인하지 않아요. 이 미리보기는 링크나 메시지를 실제로 만들지 않아요.")
        .font(.footnote)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(18)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private var activeNotice: some SwiftUI.View {
    Label(
      "시간이 지나도 상대방 신고, 매칭 불이익, 긴급 구조가 자동으로 실행되지 않아요.",
      systemImage: "exclamationmark.shield"
    )
    .font(.footnote)
    .foregroundStyle(secondaryText)
    .fixedSize(horizontal: false, vertical: true)
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  @ViewBuilder
  private var actionGroup: some SwiftUI.View {
    VStack(spacing: 9) {
      switch state {
      case .draft:
        primaryButton("합성 초대 상태 준비") { state = .inviteReady }
        destructiveTextButton("계획 삭제") { state = .empty }
      case .inviteReady:
        primaryButton("합성 확인 상태로 진행") { state = .acknowledged }
        secondaryButton("초대 준비 취소") { state = .canceled }
      case .acknowledged:
        primaryButton("계획 시작") { state = .active }
        secondaryButton("계획 취소") { state = .canceled }
      case .active:
        primaryButton("안전하게 돌아왔어요") { state = .checkedIn }
        secondaryButton("1시간 연장") { state = .extended }
        destructiveTextButton("계획 취소") { state = .canceled }
      case .extended:
        primaryButton("안전하게 돌아왔어요") { state = .checkedIn }
        destructiveTextButton("계획 취소") { state = .canceled }
      case .checkedIn, .canceled, .expired:
        primaryButton("계획 삭제하고 돌아가기") { state = .empty }
      case .empty, .error:
        EmptyView()
      }
    }
  }

  private func primaryButton(_ title: String, action: @escaping () -> Void) -> some SwiftUI.View {
    Button(title, action: action)
      .buttonStyle(DateSafetyPrimaryButtonStyle(accent: accent, foreground: background))
  }

  private func secondaryButton(_ title: String, action: @escaping () -> Void) -> some SwiftUI.View {
    Button(title, action: action)
      .font(.headline)
      .foregroundStyle(primaryText)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(surface)
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func destructiveTextButton(_ title: String, action: @escaping () -> Void) -> some SwiftUI.View {
    Button(title, action: action)
      .font(.headline)
      .foregroundStyle(Color.red.opacity(0.84))
      .frame(maxWidth: .infinity, minHeight: 48)
  }

  private var errorView: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 0) {
        brandHeader

        DSKitAsset.Bx.transferError.swiftUIImage
          .resizable()
          .scaledToFit()
          .frame(maxWidth: .infinity)
          .frame(height: dynamicTypeSize.isAccessibilitySize ? 180 : 240)
          .accessibilityHidden(true)
          .padding(.top, 34)

        Text("계획 상태를 불러오지 못했어요.")
          .font(dynamicTypeSize.isAccessibilitySize ? .title.bold() : .largeTitle.bold())
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 28)

        Text("합성 계획은 바뀌지 않았어요. 연결이 안정되면 같은 화면에서 다시 확인할 수 있어요.")
          .font(.body)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 14)

        Button("다시 시도") {
          showsRecoveredNotice = true
          state = .draft
        }
        .buttonStyle(DateSafetyPrimaryButtonStyle(accent: accent, foreground: background))
        .padding(.top, 28)

        Text("오류 중에도 연락처 조회, 위치 추적, 실제 발송은 실행되지 않아요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, 12)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 30)
    }
  }

  private var stateLabel: String {
    switch state {
    case .draft: return "작성 중"
    case .inviteReady: return "초대 준비"
    case .acknowledged: return "확인됨"
    case .active: return "진행 중"
    case .extended: return "연장됨"
    case .checkedIn: return "체크인 완료"
    case .canceled: return "취소됨"
    case .expired: return "만료됨"
    case .empty, .error: return ""
    }
  }

  private var stateSymbol: String {
    switch state {
    case .checkedIn: return "checkmark.circle.fill"
    case .canceled, .expired: return "xmark.circle"
    case .active, .extended: return "clock.fill"
    default: return "link"
    }
  }

  private var stateTitle: String {
    switch state {
    case .draft: return "보여줄 정보를 먼저 확인해요."
    case .inviteReady: return "합성 초대 상태를 준비했어요."
    case .acknowledged: return "합성 확인이 기록됐어요."
    case .active: return "약속이 진행 중이에요."
    case .extended: return "확인 시간을 1시간 연장했어요."
    case .checkedIn: return "안전 체크인을 마쳤어요."
    case .canceled: return "계획을 취소했어요."
    case .expired: return "계획이 만료됐어요."
    case .empty, .error: return ""
    }
  }

  private var stateBody: String {
    switch state {
    case .draft:
      return "아직 아무것도 공유되지 않았어요. 아래 정보는 모두 합성 데이터예요."
    case .inviteReady:
      return "실제 링크나 메시지는 만들지 않았어요. 다음 단계는 별도의 합성 수신 확인이에요."
    case .acknowledged:
      return "확인은 전달 성공이나 상대 신원 확인을 뜻하지 않아요. 시작 전 언제든 취소할 수 있어요."
    case .active:
      return "돌아온 뒤 직접 체크인하거나 확인 시간을 연장할 수 있어요. 배경 위치 추적은 하지 않아요."
    case .extended:
      return "연장은 내가 선택한 확인 시간만 바꿔요. 실시간 위치나 약속 상대 정보는 만들지 않아요."
    case .checkedIn:
      return "합성 계획을 종료했고 초대 상태도 닫았어요. 실제 알림이나 긴급 조치는 없었어요."
    case .canceled:
      return "합성 초대 상태를 닫았어요. 추천이나 채팅 이용에는 영향이 없어요."
    case .expired:
      return "합성 초대 상태가 더 이상 열리지 않아요. 만료는 위험이나 사건을 의미하지 않아요."
    case .empty, .error:
      return ""
    }
  }
}

private struct DateSafetyPrimaryButtonStyle: SwiftUI.ButtonStyle {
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
