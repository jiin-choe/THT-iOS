//
//  TFFilledField.swift
//  SignUp
//
//  회원가입 리디자인 2026 : 밑줄(TFBaseField) 인풋을 대체하는 "채워진(filled) 라운드 인풋".
//  공유 컴포넌트를 건드리지 않고 SignUp 안에서만 안전하게 교체하기 위한 신규 부품.
//
//  상태: 기본(placeholder) / 포커스(골드 테두리+글로우) / 입력됨 / 에러(빨강 테두리)
//  옵션: description(하단 안내문), maxLength(우하단 카운터)
//
//  기존 사용처와의 호환:
//   - .rx.text           (읽기/바인더)  → TFCounterTextField, TFBaseField 대체 가능
//   - .send(action:)      (.bind / .error(message:))
//   - .becomeFirstResponder()
//   - .textField          (keyboardType 등 세부 설정용)
//

import UIKit

import DSKit
import SnapKit
import Then
import RxSwift
import RxCocoa

public final class TFFilledField: UIControl {

  // MARK: - Action (기존 VC 바인딩 호환)
  public enum Action {
    case bind(text: String)
    case error(message: String)
  }

  private enum Metric {
    static let corner: CGFloat = 14
    static let height: CGFloat = 56
    static let hInset: CGFloat = 16
  }

  private enum Palette {
    static let fill = DSKitAsset.Color.neutral600.color        // #222 채워진 표면
    static let fillFocus = DSKitAsset.Color.neutral500.color    // 포커스 시 살짝 밝게
    static let border = DSKitAsset.Color.primary500.color       // 골드 포커스 테두리
    static let error = DSKitAsset.Color.error.color
    static let text = DSKitAsset.Color.neutral50.color
    static let placeholder = DSKitAsset.Color.neutral400.color
    static let caption = DSKitAsset.Color.neutral400.color
  }

  // MARK: - Public
  public let textField = UITextField().then {
    $0.textColor = Palette.text
    $0.font = .thtH3B
    $0.autocapitalizationType = .none
    $0.autocorrectionType = .no
    $0.spellCheckingType = .no
    $0.tintColor = DSKitAsset.Color.primary500.color
  }

  public var placeholder: String? {
    get { textField.placeholder }
    set { setPlaceholder(newValue) }
  }

  // MARK: - Private views
  private let container = UIView().then {
    $0.backgroundColor = Palette.fill
    $0.layer.cornerRadius = Metric.corner
    $0.layer.borderWidth = 1.5
    $0.layer.borderColor = UIColor.clear.cgColor
  }

  private lazy var clearBtn = UIButton().then {
    $0.setImage(DSKitAsset.Image.Icons.closeCircle.image, for: .normal)
    $0.isHidden = true
  }

  private lazy var descriptionLabel = UILabel().then {
    $0.font = .thtCaption1M
    $0.textColor = Palette.caption
    $0.numberOfLines = 2
    $0.text = descriptionText
    $0.isHidden = (descriptionText == nil)
  }

  private lazy var errorLabel = UILabel().then {
    $0.font = .thtCaption1M
    $0.textColor = Palette.error
    $0.numberOfLines = 2
    $0.isHidden = true
  }

  private lazy var counterLabel = UILabel().then {
    $0.font = .thtCaption1M
    $0.textColor = Palette.caption
    $0.textAlignment = .right
    $0.isHidden = (maxLength == nil)
  }

  // MARK: - Config
  private let descriptionText: String?
  private let maxLength: Int?
  private var isErrorState = false

  // MARK: - Init
  public init(placeholder: String?, description: String? = nil, maxLength: Int? = nil) {
    self.descriptionText = description
    self.maxLength = maxLength
    super.init(frame: .zero)
    makeUI()
    bindAction()
    setPlaceholder(placeholder)
    updateCounter()
  }

  @MainActor required init?(coder: NSCoder) {
    self.descriptionText = nil
    self.maxLength = nil
    super.init(coder: coder)
    makeUI()
    bindAction()
    setPlaceholder(nil)
    updateCounter()
  }

  // MARK: - Layout
  private func makeUI() {
    addSubviews(container, descriptionLabel, errorLabel, counterLabel)
    container.addSubviews(textField, clearBtn)

    container.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.height.equalTo(Metric.height)
    }

    clearBtn.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.trailing.equalToSuperview().inset(Metric.hInset)
      $0.size.equalTo(22)
    }

    textField.snp.makeConstraints {
      $0.leading.equalToSuperview().inset(Metric.hInset)
      $0.top.bottom.equalToSuperview()
      $0.trailing.equalTo(clearBtn.snp.leading).offset(-8)
    }

    // 하단: 안내문(왼쪽) + 카운터(오른쪽) 같은 라인
    descriptionLabel.snp.makeConstraints {
      $0.top.equalTo(container.snp.bottom).offset(10)
      $0.leading.equalToSuperview()
      $0.bottom.equalToSuperview()
    }
    errorLabel.snp.makeConstraints {
      $0.top.equalTo(container.snp.bottom).offset(10)
      $0.leading.equalToSuperview()
      $0.bottom.equalToSuperview()
    }
    counterLabel.setContentHuggingPriority(.required, for: .horizontal)
    counterLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
    counterLabel.snp.makeConstraints {
      $0.centerY.equalTo(descriptionLabel)
      $0.trailing.equalToSuperview()
      $0.width.greaterThanOrEqualTo(36)
      $0.leading.greaterThanOrEqualTo(descriptionLabel.snp.trailing).offset(8)
    }
  }

  private func bindAction() {
    clearBtn.addAction(UIAction { [weak self] _ in
      guard let self else { return }
      self.textField.text = ""
      self.textField.sendActions(for: .editingChanged)
      self.updateAfterChange()
    }, for: .touchUpInside)

    textField.addAction(UIAction { [weak self] _ in self?.setFocused(true) }, for: .editingDidBegin)
    textField.addAction(UIAction { [weak self] _ in self?.setFocused(false) }, for: .editingDidEnd)
    textField.addAction(UIAction { [weak self] _ in
      guard let self else { return }
      self.clampToMaxLength()
      self.updateAfterChange()
    }, for: .editingChanged)
  }

  // MARK: - State
  @discardableResult
  public override func becomeFirstResponder() -> Bool {
    textField.becomeFirstResponder()
  }

  public func send(action: Action) {
    switch action {
    case .bind(let text):
      textField.text = text
      clearError()
      updateAfterChange()
    case .error(let message):
      showError(message)
    }
  }

  private func setPlaceholder(_ text: String?) {
    textField.attributedPlaceholder = NSAttributedString(
      string: text ?? "",
      attributes: [.foregroundColor: Palette.placeholder, .font: UIFont.thtH3B]
    )
  }

  private func setFocused(_ focused: Bool) {
    guard !isErrorState else { return }
    UIView.animate(withDuration: 0.15) {
      self.container.backgroundColor = focused ? Palette.fillFocus : Palette.fill
      self.container.layer.borderColor = (focused ? Palette.border : UIColor.clear).cgColor
    }
  }

  private func showError(_ message: String) {
    isErrorState = true
    errorLabel.text = message
    errorLabel.isHidden = false
    descriptionLabel.isHidden = true
    container.layer.borderColor = Palette.error.cgColor
    container.backgroundColor = Palette.fill
  }

  private func clearError() {
    guard isErrorState else { return }
    isErrorState = false
    errorLabel.isHidden = true
    descriptionLabel.isHidden = (descriptionText == nil)
    container.layer.borderColor = UIColor.clear.cgColor
  }

  private func clampToMaxLength() {
    guard let maxLength, let text = textField.text, text.count > maxLength else { return }
    textField.text = String(text.prefix(maxLength))
  }

  fileprivate func updateAfterChange() {
    clearError()
    let hasText = !(textField.text ?? "").isEmpty
    clearBtn.isHidden = !hasText
    updateCounter()
  }

  private func updateCounter() {
    guard let maxLength else { return }
    let count = textField.text?.count ?? 0
    counterLabel.text = "\(count)/\(maxLength)"
  }
}

// MARK: - Rx (기존 .rx.text 사용처 호환 — TFCounterTextField/TFBaseField 대체)
public extension Reactive where Base: TFFilledField {
  var text: ControlProperty<String> {
    return base.textField.rx.text.orEmpty
  }
}
