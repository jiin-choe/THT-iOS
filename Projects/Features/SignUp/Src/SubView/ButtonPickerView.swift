//
//  ButtonPickerView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/16.
//

import UIKit

import DSKit

class ButtonPickerView: UIControl {

  private let title: String
  private let targetString: String
  private let option1: String
  private let option2: String

  var tapAction: (() -> ())?

  var selectedOption: ButtonOption? = nil {
    didSet {
      if let selectedOption {
        changeButtonStatus(option: selectedOption)
        sendActions(for: .valueChanged)
      }
    }
  }

  enum ButtonOption: Equatable {
    case left
    case right
  }

  init(title: String, targetString: String, option1: String, option2: String) {
    self.title = title
    self.targetString = targetString
    self.option1 = option1
    self.option2 = option2

    super.init(frame: .zero)

    makeUI()
  }
  
  required init?(coder: NSCoder) {
    self.title = ""
    self.targetString = ""
    self.option1 = ""
    self.option2 = ""
    super.init(coder: coder)
    makeUI()
  }
  
  lazy var titleLabel: UILabel = UILabel().then {
    $0.text = title
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = .thtH1B
    $0.setTextWithLetterSpacing(text: $0.text, letterSpacing: -3)
    $0.asColor(targetString: targetString, color: DSKitAsset.Color.neutral50.color)
  }

  lazy var buttonHStackView = UIStackView().then {
    $0.axis = .horizontal
    $0.addArrangedSubviews([option1Btn, option2Btn])
    $0.distribution = .fillEqually
    $0.alignment = .fill
    $0.spacing = 12
  }

  lazy var option1Btn = CTAButton(btnTitle: option1, initialStatus: false)

  lazy var option2Btn = CTAButton(btnTitle: option2, initialStatus: false)

  // 리디자인: 선택 카드 색 (시안 기준)
  private enum CardColor {
    static let fill = DSKitAsset.Color.neutral600.color
    static let title = DSKitAsset.Color.neutral300.color
    static let selectedFill = DSKitAsset.Color.primary500.color.withAlphaComponent(0.16)
    static let selectedTitle = DSKitAsset.Color.primary500.color
    static let selectedBorder = DSKitAsset.Color.primary500.color
  }

  func makeUI() {

    addSubviews(
      titleLabel,
      buttonHStackView
    )

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().inset(frame.height * 0.09)
      $0.leading.trailing.equalToSuperview()
    }

    buttonHStackView.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.top.equalTo(titleLabel.snp.bottom).offset(30)
      $0.height.equalTo(58)
      $0.bottom.equalToSuperview()
    }

    [option1Btn, option2Btn].forEach {
      $0.layer.cornerRadius = 12
      $0.layer.borderWidth = 1.5
      $0.titleLabel?.font = .thtH4B
    }
    option1Btn.addAction(UIAction { [weak self] _ in
      self?.selectedOption = .left
    }, for: .touchUpInside)
    option2Btn.addAction(UIAction { [weak self] _ in
      self?.selectedOption = .right
    }, for: .touchUpInside)

    applyCardStyle(option1Btn, selected: false)
    applyCardStyle(option2Btn, selected: false)
  }

  func handleSelectedState(_ option: ButtonOption) {
    self.selectedOption = option
  }

  func changeButtonStatus(option: ButtonOption) {
    applyCardStyle(option1Btn, selected: option == .left)
    applyCardStyle(option2Btn, selected: option == .right)
  }

  // 리디자인: CTAButton 기본 색 대신 선택 카드 스타일 직접 적용
  private func applyCardStyle(_ button: CTAButton, selected: Bool) {
    button.backgroundColor = selected ? CardColor.selectedFill : CardColor.fill
    button.setTitleColor(selected ? CardColor.selectedTitle : CardColor.title, for: .normal)
    button.layer.borderColor = (selected ? CardColor.selectedBorder : UIColor.clear).cgColor
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI
import DSKit

struct ButtonPickerViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      let text = "성별, 생일을 입력해주세요"
      let target = "성별, 생일"

      return ButtonPickerView(title: text, targetString: target, option1: "여자", option2: "남자")
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
