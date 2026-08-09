//
//  TFButtonPickerView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//

import UIKit

import DSKit

class TFButtonPickerView: UIControl {
  enum TitleType {
    case header
    case sub
  }

  struct Option: Equatable {
    let key: Int
    let value: String
  }// = (key: Int, value: String)

  private let title: String
  private let targetString: String
  private var options: [CTAButton] = []

  var selectedOption: Option? = nil {
    didSet {
      if let selectedOption {
        changeButtonStatus(selectedOption)
        sendActions(for: .valueChanged)
      }
    }
  }

  private let titleType: TitleType

  init(title: String, targetString: String, options: [String], titleType: TitleType = .header) {
    self.title = title
    self.targetString = targetString
    self.titleType = titleType

    super.init(frame: .zero)
    createButtons(options)
    makeUI()
  }

  required init?(coder: NSCoder) {
    self.title = ""
    self.targetString = ""
    self.titleType = .header
    super.init(coder: coder)
    createButtons([])
    makeUI()
  }

  lazy var titleLabel = UILabel().then {
    $0.text = title
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = self.titleType == .header ? .thtH1B : .thtH4M
    $0.asColor(targetString: targetString, color: DSKitAsset.Color.neutral50.color)
  }

  lazy var buttonHStackView = UIStackView().then {
    $0.axis = .horizontal
    $0.distribution = .fillEqually
    $0.alignment = .fill
    $0.spacing = 12.adjustedH
  }

  // 리디자인: 선택 카드 색 (시안 기준)
  private enum CardColor {
    static let fill = DSKitAsset.Color.neutral600.color                       // 미선택 채워진 표면
    static let title = DSKitAsset.Color.neutral300.color                      // 미선택 글자 (읽히게)
    static let selectedFill = DSKitAsset.Color.primary500.color.withAlphaComponent(0.16) // 선택 골드-딤
    static let selectedTitle = DSKitAsset.Color.primary500.color             // 선택 골드 글자
    static let selectedBorder = DSKitAsset.Color.primary500.color            // 선택 골드 테두리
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
  }

  func createButtons(_ pairs: [String]) {
    pairs.enumerated().forEach { index, value in
      let button = CTAButton(btnTitle: value, initialStatus: false)
      button.addAction(UIAction { [weak self] _ in
        self?.handleSelectedState(Option(key: index, value: value))
      }, for: .touchUpInside)
      button.titleLabel?.font = .thtH4B
      button.layer.cornerRadius = 12
      button.layer.borderWidth = 1.5
      self.buttonHStackView.addArrangedSubview(button)
      self.options.append(button)
      applyCardStyle(button, selected: false)
    }
  }

  func handleSelectedState(_ option: Option) {
    self.selectedOption = option
  }

  func changeButtonStatus(_ selectedOption: Option) {
    options.enumerated().forEach { (index, element) in
      applyCardStyle(element, selected: index == selectedOption.key)
    }
  }

  // 리디자인: CTAButton의 기본 색 로직 대신 선택 카드 스타일을 직접 적용
  private func applyCardStyle(_ button: CTAButton, selected: Bool) {
    button.backgroundColor = selected ? CardColor.selectedFill : CardColor.fill
    button.setTitleColor(selected ? CardColor.selectedTitle : CardColor.title, for: .normal)
    button.layer.borderColor = (selected ? CardColor.selectedBorder : UIColor.clear).cgColor
  }
}
