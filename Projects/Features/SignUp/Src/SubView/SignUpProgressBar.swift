//
//  SignUpProgressBar.swift
//  SignUp
//
//  회원가입 리디자인 2026 : 상단 진행바 (재사용 컴포넌트)
//  라운드 트랙 + 골드 그라디언트 fill + 은은한 골드 글로우 + 선단 하이라이트 도트.
//  각 화면 상단에 붙여 progress(0.0~1.0)만 지정하면 된다. (기존 API 유지)
//

import UIKit
import DSKit
import SnapKit
import Then

enum SignUpProgressStep {
  static let totalStage: Float = 14

  static let email: CGFloat = progress(1)
  static let policy: CGFloat = progress(2)
  static let nickname: CGFloat = progress(3)
  static let gender: CGFloat = progress(4)
  static let preferGender: CGFloat = progress(5)
  static let photo: CGFloat = progress(6)
  static let height: CGFloat = progress(7)
  static let alcoholTobacco: CGFloat = progress(8)
  static let religion: CGFloat = progress(9)
  static let interest: CGFloat = progress(10)
  static let idealType: CGFloat = progress(11)
  static let introduction: CGFloat = progress(12)
  static let location: CGFloat = progress(13)
  static let hideFriends: CGFloat = progress(14)

  private static func progress(_ stage: CGFloat) -> CGFloat {
    stage / CGFloat(totalStage)
  }
}

enum ShortSignUpProgressStep: Int, CaseIterable {
  case nickname = 1
  case identity
  case preference
  case photo
  case region

  var progress: CGFloat {
    CGFloat(rawValue) / CGFloat(Self.allCases.count)
  }

  var label: String {
    "필수 가입 \(rawValue) / \(Self.allCases.count)"
  }
}

final class SignUpProgressHeader: UIView {
  private let label = UILabel().then {
    $0.font = .thtCaption1B
    $0.textColor = DSKitAsset.Color.primary500.color
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 1
    $0.isHidden = true
  }

  private let progressBar: SignUpProgressBar
  private lazy var stack = UIStackView(arrangedSubviews: [label, progressBar]).then {
    $0.axis = .vertical
    $0.spacing = 8
    $0.alignment = .fill
  }

  var progress: CGFloat {
    get { progressBar.progress }
    set { progressBar.progress = newValue }
  }

  init(progress: CGFloat) {
    self.progressBar = SignUpProgressBar(progress: progress)
    super.init(frame: .zero)

    progressBar.isAccessibilityElement = false
    directionalLayoutMargins = .zero
    addSubview(stack)
    stack.snp.makeConstraints { $0.edges.equalTo(layoutMarginsGuide) }
    progressBar.snp.makeConstraints { $0.height.equalTo(4) }
  }

  @MainActor required init?(coder: NSCoder) {
    nil
  }

  func setRequiredStep(
    _ step: ShortSignUpProgressStep?,
    resumed: Bool = false
  ) {
    directionalLayoutMargins = NSDirectionalEdgeInsets(
      top: 0,
      leading: step == nil ? 0 : 32,
      bottom: 0,
      trailing: 0
    )
    let visibleText = step.map {
      resumed ? "\($0.label) · 이전 입력 불러옴" : $0.label
    }
    label.text = visibleText
    label.accessibilityLabel = resumed
      ? "\(step?.label ?? "가입"). \(SignupDraftResumePolicy.notice)"
      : visibleText
    label.isHidden = visibleText == nil
  }
}

public final class SignUpProgressBar: UIView {

  // 트랙 (배경)
  private let track = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral600.color
    $0.clipsToBounds = true
  }

  // fill 컨테이너 (글로우용 — 클립 안 함)
  private let fill = UIView().then {
    $0.backgroundColor = .clear
    $0.clipsToBounds = false
    $0.layer.shadowColor = DSKitAsset.Color.primary500.color.cgColor
    $0.layer.shadowRadius = 4
    $0.layer.shadowOpacity = 0.55
    $0.layer.shadowOffset = .zero
  }

  // 골드 그라디언트 (primary500 → primary400 밝은 골드)
  private let gradient = CAGradientLayer().then {
    $0.colors = [
      DSKitAsset.Color.primary500.color.cgColor,
      DSKitAsset.Color.primary400.color.cgColor
    ]
    $0.startPoint = CGPoint(x: 0, y: 0.5)
    $0.endPoint = CGPoint(x: 1, y: 0.5)
    $0.masksToBounds = true
  }

  // 선단 하이라이트 도트 (진행 끝의 밝은 점 — 모던 포인트)
  private let tipDot = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.primary400.color
    $0.clipsToBounds = true
  }

  /// 0.0 ~ 1.0
  public var progress: CGFloat = 0 {
    didSet {
      guard oldValue != progress else { return }
      setNeedsLayout()
      UIView.animate(withDuration: 0.35, delay: 0, options: [.curveEaseInOut]) {
        self.layoutIfNeeded()
      }
    }
  }

  public init(progress: CGFloat = 0) {
    self.progress = progress
    super.init(frame: .zero)
    addSubview(track)
    fill.layer.addSublayer(gradient)
    addSubview(fill)
    addSubview(tipDot)
  }

  @MainActor required init?(coder: NSCoder) {
    super.init(coder: coder)
    addSubview(track)
    fill.layer.addSublayer(gradient)
    addSubview(fill)
    addSubview(tipDot)
  }

  public override func layoutSubviews() {
    super.layoutSubviews()

    let h = bounds.height
    let radius = h / 2
    let clamped = max(0.03, min(1.0, progress))

    track.frame = bounds
    track.layer.cornerRadius = radius

    let fillWidth = max(h, bounds.width * clamped)
    // 애니메이션 중 좌표만 갱신 (레이어 암묵 애니메이션 방지)
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    fill.frame = CGRect(x: 0, y: 0, width: fillWidth, height: h)
    fill.layer.cornerRadius = radius
    gradient.frame = fill.bounds
    gradient.cornerRadius = radius

    // 선단 도트: fill 끝 중앙, 진행이 거의 끝(>0.98)이면 숨김
    let dotSize = h + 2
    tipDot.frame = CGRect(x: fillWidth - dotSize, y: (h - dotSize) / 2, width: dotSize, height: dotSize)
    tipDot.layer.cornerRadius = dotSize / 2
    tipDot.isHidden = clamped > 0.98
    CATransaction.commit()
  }
}
