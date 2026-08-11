import Core
import DSKit
import SwiftUI
import UIKit

public enum AccountIdentityKind: Equatable {
  case phone
  case email
  case social

  init?(menuTitle: String) {
    switch menuTitle {
    case "핸드폰 번호": self = .phone
    case "이메일": self = .email
    case "연동된 SNS": self = .social
    default: return nil
    }
  }
}

struct AccountIdentityPresentation: Equatable {
  let navigationTitle: String
  let heading: String
  let displayedValue: String
  let purpose: String
  let changeBoundary: String
  let symbol: String
  let mutationAllowed: Bool
}

enum AccountIdentityPresentationPolicy {
  static func make(
    kind: AccountIdentityKind,
    value: String?
  ) -> AccountIdentityPresentation {
    switch kind {
    case .phone:
      return AccountIdentityPresentation(
        navigationTitle: "핸드폰 번호",
        heading: "가입한 핸드폰 번호",
        displayedValue: maskedPhone(value),
        purpose: "로그인과 계정 보호에 사용하는 정보예요. 프로필에는 공개되지 않아요.",
        changeBoundary: "최근 재인증과 새 번호 소유권 확인 절차가 준비되기 전에는 앱에서 변경할 수 없어요.",
        symbol: "phone.fill",
        mutationAllowed: false
      )
    case .email:
      return AccountIdentityPresentation(
        navigationTitle: "이메일",
        heading: "등록한 이메일",
        displayedValue: maskedEmail(value),
        purpose: "계정 안내와 복구에 사용하는 정보예요. 프로필에는 공개되지 않아요.",
        changeBoundary: "최근 재인증과 새 이메일 소유권 확인 절차가 준비되기 전에는 앱에서 변경할 수 없어요.",
        symbol: "envelope.fill",
        mutationAllowed: false
      )
    case .social:
      return AccountIdentityPresentation(
        navigationTitle: "연동된 SNS",
        heading: "로그인 연결 상태",
        displayedValue: normalizedValue(value),
        purpose: "로그인 연결에 사용하는 정보예요. 프로필에는 공개되지 않아요.",
        changeBoundary: "최근 재인증과 제공자 확인 절차가 준비되기 전에는 앱에서 연결을 바꾸거나 해제할 수 없어요.",
        symbol: "person.crop.circle.badge.checkmark",
        mutationAllowed: false
      )
    }
  }

  private static func maskedPhone(_ value: String?) -> String {
    let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    guard raw.isEmpty == false else { return "등록되지 않음" }
    let digits = raw.filter(\.isNumber)
    guard digits.count >= 7 else { return "등록됨" }
    return "\(digits.prefix(3)) •••• \(digits.suffix(4))"
  }

  private static func maskedEmail(_ value: String?) -> String {
    let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    guard raw.isEmpty == false else { return "등록되지 않음" }
    let parts = raw.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
    guard parts.count == 2, parts[0].isEmpty == false, parts[1].isEmpty == false else {
      return "등록됨"
    }
    return "\(parts[0].prefix(2))•••@\(parts[1])"
  }

  private static func normalizedValue(_ value: String?) -> String {
    let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return raw.isEmpty ? "연결 정보 없음" : raw
  }
}

final class AccountIdentityReadOnlyViewController: TFBaseViewController {
  private let presentation: AccountIdentityPresentation
  private let onSupport: () -> Void
  private lazy var hostingController = UIHostingController(
    rootView: AccountIdentityReadOnlyView(
      presentation: presentation,
      onSupport: onSupport
    )
  )

  init(
    presentation: AccountIdentityPresentation,
    onSupport: @escaping () -> Void
  ) {
    self.presentation = presentation
    self.onSupport = onSupport
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    addChild(hostingController)
    view.addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.topAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.topAnchor,
        constant: 56
      ),
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    hostingController.didMove(toParent: self)
  }

  override func navigationSetting() {
    super.navigationSetting()
    setBackButton()

    let titleLabel = UILabel()
    titleLabel.text = presentation.navigationTitle
    titleLabel.textColor = DSKitAsset.Color.neutral50.color
    titleLabel.font = .preferredFont(forTextStyle: .headline)
    titleLabel.adjustsFontForContentSizeCategory = true
    titleLabel.numberOfLines = 1
    titleLabel.adjustsFontSizeToFitWidth = true
    titleLabel.minimumScaleFactor = 0.8
    view.addSubview(titleLabel)
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
      titleLabel.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 16),
      titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
    ])
  }
}

struct AccountIdentityReadOnlyView: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let presentation: AccountIdentityPresentation
  let onSupport: () -> Void

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  var body: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 20) {
        intro
        identityValue
        securityBoundary
        supportButton
      }
      .padding(.horizontal, 20)
      .padding(.top, 14)
      .padding(.bottom, 32)
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
  }

  private var intro: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 8) {
      Text(presentation.heading)
        .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)
      Text(presentation.purpose)
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var identityValue: some SwiftUI.View {
    HStack(alignment: .center, spacing: 14) {
      Image(systemName: presentation.symbol)
        .font(.title3.weight(.semibold))
        .foregroundStyle(accent)
        .frame(width: 44, height: 44)
        .background(elevatedSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))

      VStack(alignment: .leading, spacing: 5) {
        Text(presentation.displayedValue)
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
          .fixedSize(horizontal: false, vertical: true)
          .privacySensitive()
        Text("읽기 전용")
          .font(.caption.weight(.semibold))
          .foregroundStyle(secondaryText)
      }

      Spacer(minLength: 0)
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .combine)
  }

  private var securityBoundary: some SwiftUI.View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: "lock.shield.fill")
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 24, height: 24)

      VStack(alignment: .leading, spacing: 5) {
        Text("안전한 변경 절차가 필요해요")
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
        Text(presentation.changeBoundary)
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(accent.opacity(0.10))
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .combine)
  }

  private var supportButton: some SwiftUI.View {
    Button(action: onSupport) {
      Label("변경 문의하기", systemImage: "envelope")
        .font(.headline)
        .frame(maxWidth: .infinity, minHeight: 52)
        .foregroundStyle(background)
        .background(accent)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .accessibilityHint("문의 및 피드백 화면으로 이동")
  }
}

public enum AccountIdentityPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let kind: AccountIdentityKind
    let value: String
    switch step {
    case "email":
      kind = .email
      value = "preview@falling.test"
    case "social":
      kind = .social
      value = "Apple"
    case "missing":
      kind = .email
      value = ""
    default:
      kind = .phone
      value = "01000000000"
    }
    return AccountIdentityReadOnlyViewController(
      presentation: AccountIdentityPresentationPolicy.make(kind: kind, value: value),
      onSupport: { }
    )
  }
}
