//
//  InquiryView.swift
//  MyPage
//
//  Created by kangho lee on 7/27/25.
//

import UIKit
import DSKit
import RxCocoa
import RxSwift

final class HeaderView: TFBaseView {
  private let titleLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
      for: .thtH5M,
      maximumPointSize: 28
    )
    $0.adjustsFontForContentSizeCategory = true
  }

  let backButton = UIButton.makeBackButton()

  override func makeUI() {
    addSubviews(titleLabel, backButton)

    backButton.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(16.adjusted)
      $0.size.equalTo(44)
      $0.centerY.equalToSuperview()
    }

    titleLabel.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.centerX.equalToSuperview()
    }
  }

  var title: String? {
    get { titleLabel.text }
    set { titleLabel.text = newValue }
  }
}

struct HeaderStyle {
  var title: String
}

public final class UserInquiryView: TFBaseView {
  private var cardHeightConstraint: NSLayoutConstraint?

  let headerView = HeaderView().then {
    $0.title = "문의하기"
  }

  private let scrollView = UIScrollView().then {
    $0.alwaysBounceVertical = true
    $0.keyboardDismissMode = .interactive
    $0.showsVerticalScrollIndicator = false
  }

  private let contentView = UIView()

  private lazy var contentStack = UIStackView(arrangedSubviews: [
    titleView,
    guideLabel,
    contentLabel,
    textView,
    contentCounterLabel,
    policyBtn,
    emailSectionStack
  ]).then {
    $0.axis = .vertical
    $0.alignment = .fill
    $0.spacing = 10
  }

  private let titleView = UILabel().then {
    $0.text = "어떤 도움이 필요하신가요?"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = UIFontMetrics(forTextStyle: .title1).scaledFont(
      for: .thtH1B,
      maximumPointSize: 42
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
  }

  private let guideLabel = UILabel().then {
    $0.text = "계정, 신고/차단, 오류, 결제 관련 문의를 남겨주세요. 이메일 답변은 선택할 수 있어요."
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtP2R)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
  }

  private lazy var emailLabel = UILabel().then {
    $0.text = "답변 받을 이메일"
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .thtEx1M)
    $0.adjustsFontForContentSizeCategory = true
  }

  private(set) lazy var emailField = TFBaseField(placeholder: "답변 받을 이메일 입력").then {
    $0.textField.keyboardType = .emailAddress
    $0.textField.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtSubTitle1R)
    $0.textField.adjustsFontForContentSizeCategory = true
    $0.textField.textColor = DSKitAsset.Color.neutral50.color
    $0.textField.attributedPlaceholder = NSAttributedString(
      string: "답변 받을 이메일 입력",
      attributes: [NSAttributedString.Key.foregroundColor: DSKitAsset.Color.disabled.color])
  }

  private lazy var contentLabel = UILabel().then {
    $0.text = "문의 내용 (필수)"
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .thtEx1M)
    $0.adjustsFontForContentSizeCategory = true
  }

  private(set) lazy var textView = TFBaseTextView(placeholder: "상황을 자세히 적어주세요").then {
    $0.textView.textColor = DSKitAsset.Color.neutral50.color
    $0.textView.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtSubTitle1R)
    $0.textView.adjustsFontForContentSizeCategory = true
    $0.textView.keyboardType = .default
  }

  private let contentCounterLabel = UILabel().then {
    $0.text = "0 / 2,000"
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .thtCaption1R)
    $0.adjustsFontForContentSizeCategory = true
    $0.textAlignment = .right
  }

  private(set) lazy var nextBtn = CTAButton(btnTitle: "보내기", initialStatus: false)

  private(set) lazy var policyBtn = PolicyCheckButton(
    title: "이메일로 답변 받기 (선택)",
    description: "켜면 입력한 이메일을 이 문의의 답변 발송 목적으로만 제공합니다.")

  private lazy var emailSectionStack = UIStackView(arrangedSubviews: [
    emailLabel,
    emailField
  ]).then {
    $0.axis = .vertical
    $0.alignment = .fill
    $0.spacing = 4
    $0.isHidden = true
  }

  private(set) lazy var cardView = TFPopUpTextBtnCard(
    title: "문의가 접수됐어요",
    description: "문의 내용을 안전하게 접수했어요.",
    btnTitle: "돌아가기"
  ).then {
    $0.isHidden = true
  }

  public override func makeUI() {
    addSubviews(
      headerView,
      scrollView,
      nextBtn,
      cardView
    )
    scrollView.addSubview(contentView)
    contentView.addSubview(contentStack)
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    headerView.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(56.adjustedH)
    }

    scrollView.snp.makeConstraints {
      $0.top.equalTo(headerView.snp.bottom)
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(nextBtn.snp.top).offset(-12)
    }

    contentView.snp.makeConstraints {
      $0.edges.equalTo(scrollView.contentLayoutGuide)
      $0.width.equalTo(scrollView.frameLayoutGuide)
    }

    contentStack.snp.makeConstraints {
      $0.top.equalToSuperview().offset(24)
      $0.leading.trailing.equalToSuperview().inset(24)
      $0.bottom.equalToSuperview().offset(-24)
    }

    contentStack.setCustomSpacing(24, after: guideLabel)
    contentStack.setCustomSpacing(2, after: contentLabel)
    contentStack.setCustomSpacing(24, after: contentCounterLabel)
    contentStack.setCustomSpacing(20, after: policyBtn)

    textView.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(150)
    }

    nextBtn.snp.makeConstraints {
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-12).priority(.high)
      $0.bottom.lessThanOrEqualTo(keyboardLayoutGuide.snp.top).offset(-12)
      $0.leading.trailing.equalToSuperview().inset(24)
      $0.height.greaterThanOrEqualTo(54)
    }

    cardView.snp.makeConstraints {
      $0.width.equalTo(310.adjusted)
      $0.leading.greaterThanOrEqualToSuperview().offset(20)
      $0.trailing.lessThanOrEqualToSuperview().offset(-20)
      $0.center.equalToSuperview()
    }
    let cardHeightConstraint = cardView.heightAnchor.constraint(
      equalToConstant: completionCardHeight
    )
    cardHeightConstraint.priority = .defaultHigh
    cardHeightConstraint.isActive = true
    self.cardHeightConstraint = cardHeightConstraint
    registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) {
      (view: UserInquiryView, _: UITraitCollection) in
      view.cardHeightConstraint?.constant = view.completionCardHeight
    }
  }

  private var completionCardHeight: CGFloat {
    traitCollection.preferredContentSizeCategory.isAccessibilityCategory ? 600 : 450.adjustedH
  }

  func setEmailReplyEnabled(_ enabled: Bool) {
    policyBtn.isSelected = enabled
    emailSectionStack.isHidden = enabled == false
    if enabled == false {
      emailField.send(action: .bind(text: ""))
    }
  }

  func scrollEmailReplyIntoView() {
    layoutIfNeeded()
    let target = emailSectionStack.convert(emailSectionStack.bounds, to: scrollView)
      .insetBy(dx: 0, dy: -20)
    scrollView.scrollRectToVisible(target, animated: false)
  }

  func setContentCount(_ count: Int) {
    contentCounterLabel.text = "\(count.formatted()) / 2,000"
    contentCounterLabel.textColor = count > UserInquirySubmissionPolicy.maximumContentLength
      ? DSKitAsset.Color.error.color
      : DSKitAsset.Color.neutral300.color
  }

  func setEmailValidationMessage(_ message: String?) {
    if let message {
      emailField.send(action: .error(message: message))
    } else {
      emailField.send(action: .bind(text: emailField.text ?? ""))
    }
  }

  func setSubmitting(_ submitting: Bool) {
    nextBtn.setTitle(submitting ? "보내는 중..." : "보내기", for: .normal)
    nextBtn.accessibilityValue = submitting ? "진행 중" : nil
  }

  func showCompletion(emailReplyEnabled: Bool) {
    let description = emailReplyEnabled
      ? "보통 1영업일 안에 입력한 이메일로 답변드려요. 메일이 보이지 않으면 스팸함도 확인해주세요."
      : "답변 이메일을 선택하지 않아 별도 메일은 발송되지 않아요. 필요한 내용을 확인해 서비스 개선에 반영할게요."
    cardView.setDescription(description)
    cardView.isHidden = false
    showDimView()
    bringSubviewToFront(cardView)
  }
}

public class PolicyCheckButton: UIControl {
  enum Image {
    static let checked = DSKitAsset.Image.Component.checkCirSelect.image
    static let unchecked = DSKitAsset.Image.Component.checkCir.image
  }

  private lazy var checkImageView = UIImageView().then {
    $0.image = Image.unchecked
  }

  private lazy var titleLabel = UILabel().then {
    $0.text = "이메일 정보 제공에 동의"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtP1Sb)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
  }

  private lazy var descriptionLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: .thtCaption1R)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
  }

  public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
    isSelected.toggle()
    self.sendActions(for: .valueChanged)
  }

  public override var isSelected: Bool {
    didSet {
      checkImageView.image = isSelected ? Image.checked : Image.unchecked
      accessibilityValue = isSelected ? "켬" : "끔"
    }
  }

  public init(title: String, description: String) {
    super.init(frame: .zero)
    self.titleLabel.text = title
    self.descriptionLabel.text = description
    makeUI()
    isAccessibilityElement = true
    accessibilityTraits = .button
    accessibilityLabel = title
    accessibilityHint = description
    accessibilityValue = "끔"
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  func makeUI() {
    addSubviews(checkImageView, titleLabel, descriptionLabel)
    
    checkImageView.snp.makeConstraints {
      $0.top.equalToSuperview().offset(12)
      $0.leading.equalToSuperview()
      $0.size.equalTo(24)
    }
    
    titleLabel.snp.makeConstraints {
      $0.centerY.equalTo(checkImageView)
      $0.leading.equalTo(checkImageView.snp.trailing).offset(8)
      $0.trailing.lessThanOrEqualToSuperview()
    }
    
    descriptionLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(4)
      $0.leading.equalTo(titleLabel)
      $0.trailing.equalToSuperview()
      $0.bottom.equalToSuperview().offset(-12)
    }

    snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(56)
    }
  }
}

extension Reactive where Base: PolicyCheckButton {
  var isSelected: ControlEvent<Bool> {
    let source = base.rx.controlEvent(.valueChanged).map { base.isSelected }
    return ControlEvent(events: source)
  }
}
