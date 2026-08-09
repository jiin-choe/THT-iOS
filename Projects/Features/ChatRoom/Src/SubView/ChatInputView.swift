//
//  ChatInputView.swift
//  Chat
//
//  Created by Kanghos on 2024/01/14.
//

import UIKit

import Core
import DSKit

final class ChatInputView: UIView {
  private var isInputEnabled = true

  lazy var attachButton: UIButton = {
    let button = UIButton(frame: .zero)
    var config = UIButton.Configuration.plain()
    config.image = DSKitAsset.Image.Icons.attach.image
    button.configuration = config
    return button
  }()
  lazy var sendButton: UIButton = {
    let button = UIButton()
    button.setImage(DSKitAsset.Image.Icons.send.image, for: .normal)
//    var config = UIButton.Configuration.plain()
//    config.image = DSKitAsset.Image.Icons.send.image
//    button.configuration = config
    return button
  }()
  lazy var field: UITextView = {
    let textField = UITextView()
    textField.layer.masksToBounds = true
    textField.font = .thtSubTitle2R
    textField.textColor = DSKitAsset.Color.neutral50.color
    textField.backgroundColor = DSKitAsset.Color.neutral600.color
    textField.isScrollEnabled = true
    textField.textContainer.lineFragmentPadding = 0
    textField.textContainerInset = .init(top: 10, left: 10, bottom: 5, right: 10)
    textField.accessibilityLabel = "메시지 입력"
    textField.accessibilityHint = "상대에게 보낼 메시지를 입력합니다."
    return textField
  }()

  private lazy var placeholderLabel: UILabel = {
    let label = UILabel()
    label.text = "메시지 보내기"
    label.font = .thtSubTitle2R
    label.textColor = DSKitAsset.Color.neutral400.color
    label.isAccessibilityElement = false
    return label
  }()

  var text: String? {
    get {
      field.text
    }
  }

  private lazy var lineView: UIView = {
    let view = UIView()
    view.backgroundColor = DSKitAsset.Color.neutral600.color
    return view
  }()

  init() {
    super.init(frame: .zero)
    makeUI()
    bind()
  }
  
  required init?(coder: NSCoder) {
    super.init(coder: coder)
    makeUI()
    bind()
  }
  
  func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    self.addSubviews(lineView, field, sendButton)
    field.addSubview(placeholderLabel)

    lineView.snp.makeConstraints {
      $0.leading.trailing.top.equalToSuperview()
      $0.height.equalTo(1)
    }

    field.snp.makeConstraints {
      $0.top.equalTo(lineView.snp.bottom).offset(10)
      $0.bottom.equalToSuperview().offset(-10)
      $0.height.equalTo(40).priority(.low)
      $0.leading.equalToSuperview().offset(10)
    }
    placeholderLabel.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(10)
      $0.centerY.equalToSuperview()
      $0.trailing.lessThanOrEqualToSuperview().inset(10)
    }
    sendButton.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.width.equalTo(50)
      $0.leading.equalTo(field.snp.trailing)
      $0.height.equalTo(40)
      $0.trailing.equalToSuperview()
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()

    field.layer.cornerRadius = field.frame.height / 2
  }

  func bind() {
    field.delegate = self
    sendButton.accessibilityLabel = "메시지 보내기"
    sendButton.accessibilityHint = "입력한 메시지를 상대에게 보냅니다."
  }

  func setDraft(_ text: String) {
    field.text = text
    textViewDidChange(field)
    field.becomeFirstResponder()
  }

  func clearDraft() {
    field.text = nil
    textViewDidChange(field)
  }

  func setInputEnabled(_ isEnabled: Bool) {
    isInputEnabled = isEnabled
    field.isEditable = isEnabled
    field.isSelectable = isEnabled
    field.alpha = isEnabled ? 1 : 0.5
    updateInputState()
    accessibilityHint = isEnabled ? nil : "현재는 메시지를 보낼 수 없습니다."
  }
}

extension ChatInputView: UITextViewDelegate {
  func textViewDidChange(_ textView: UITextView) {
    updateInputState()
  }

  private func updateInputState() {
    let hasText = !(field.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    placeholderLabel.isHidden = hasText
    sendButton.isEnabled = isInputEnabled && hasText
    sendButton.alpha = isInputEnabled ? 1 : 0.4
    let image = hasText && isInputEnabled
    ? DSKitAsset.Image.Icons.sendSelected.image
    : DSKitAsset.Image.Icons.send.image
    sendButton.setImage(image, for: .normal)
  }
}

extension Reactive where Base: ChatInputView {
  var sendButtonTap: ControlEvent<String> {
    let source: Observable<String> = base.sendButton.rx.tap
      .withLatestFrom(self.base.field.rx.text.orEmpty)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .flatMap { text -> Observable<String> in
          if !text.isEmpty {
            return .just(text)
          } else {
            return .empty()
          }
        }
      return ControlEvent(events: source)
    }
}


#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct ChatInputViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
      UIViewPreview {
        let view = ChatInputView()

        return view
      }
      .frame(width: UIScreen.main.bounds.width, height: 60)
      .previewLayout(.sizeThatFits)
  }
}
#endif
