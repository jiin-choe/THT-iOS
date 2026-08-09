//
//  EmailInputViewController.swift
//  Falling
//
//  Created by Hoo's MacBookPro on 2023/08/06.
//

import UIKit

import DSKit

final class EmailInputViewController: BaseSignUpVC<EmailInputViewModel>, StageProgressable {
  var stage: Float = 1

  private lazy var titleLable: UILabel = UILabel().then {
    $0.text = "이메일 입력"
    $0.font = .thtH1B
    $0.textColor = DSKitAsset.Color.neutral50.color
  }

  // 리디자인: 상단 진행바
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.email)

  // 리디자인: 밑줄 → 채워진(filled) 인풋
  private lazy var emailTextField = TFFilledField(placeholder: "welcome@falling.com").then {
    $0.textField.keyboardType = .emailAddress
    $0.textField.textContentType = .emailAddress
    $0.textField.returnKeyType = .next
    $0.textField.accessibilityLabel = "이메일"
  }

  private lazy var descriptionView = TFMultiLineDescriptionView(description: "이메일 계정 인증으로 로그인 문제가 생길 시 이메일로\n계정 복구를 진행합니다. 따로 프로필에 표시 되지 않습니다.")

  private lazy var autoDomainListView: UIStackView = UIStackView().then {
    $0.axis = .vertical
    $0.spacing = 8
    $0.alignment = .leading
  }

  private lazy var naverDomainBtn = EmailDomainBtn(emailDomain: .naver)
  private lazy var gmailDomainBtn = EmailDomainBtn(emailDomain: .gmail)
  private lazy var kakaoDomainBtn = EmailDomainBtn(emailDomain: .kakao)

  private lazy var nextButton = CTAButton(btnTitle: "다음",
                                          initialStatus: false)

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    emailTextField.becomeFirstResponder()
  }

  override func makeUI() {
    [
      progressBar,
      titleLable,
      emailTextField,
      autoDomainListView,
      descriptionView,
      nextButton
    ].forEach { view.addSubview($0) }

    [naverDomainBtn, gmailDomainBtn, kakaoDomainBtn]
      .forEach { autoDomainListView.addArrangedSubview($0)
        $0.isHidden = true
      }

    progressBar.snp.makeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    titleLable.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.top.equalTo(progressBar.snp.bottom).offset(40.adjustedH)
    }

    emailTextField.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLable)
      $0.top.equalTo(titleLable.snp.bottom).offset(32)
    }

    autoDomainListView.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLable).offset(4)
      $0.top.equalTo(emailTextField.snp.bottom).offset(8)
    }

    descriptionView.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLable)
      $0.top.equalTo(autoDomainListView.snp.bottom).offset(8)
    }

    nextButton.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLable)
      $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top).offset(-16)
      $0.height.equalTo(52.adjustedH)
    }
  }

  override func bindViewModel() {
    let emailTFStrDriver = emailTextField.rx.text.asDriver()

    emailTFStrDriver
      .drive(naverDomainBtn.rx.setTitle, gmailDomainBtn.rx.setTitle, kakaoDomainBtn.rx.setTitle)
      .disposed(by: disposeBag)

    let input = EmailInputViewModel.Input(
      viewDidAppear: rx.viewDidAppear.asDriver().map { _ in },
      emailText: emailTFStrDriver,
      nextBtnTap: nextButton.rx.tap.asDriver(),
      naverBtnTapped: naverDomainBtn.rx.tap.asDriver(),
      kakaoBtnTapped: kakaoDomainBtn.rx.tap.asDriver(),
      gmailBtnTapped: gmailDomainBtn.rx.tap.asDriver(),
      backButtonTap: backButton.rx.tap.asSignal()
    )

    let output = viewModel.transform(input: input)

    output.buttonState
      .drive(nextButton.rx.buttonStatus, nextButton.rx.isEnabled)
      .disposed(by: disposeBag)

    output.emailTextStatus
      .drive(with: self, onNext: { vc, state in
        let currentText = vc.emailTextField.textField.text ?? ""
        switch state {
        case .empty, .valid:
          vc.emailTextField.send(action: .bind(text: currentText))
          vc.autoDomainListView.arrangedSubviews.forEach { $0.isHidden = true }
        case .invalid:
          if currentText.contains("@") {
            vc.emailTextField.send(action: .error(message: "올바른 이메일 주소를 입력해주세요."))
          } else {
            vc.emailTextField.send(action: .bind(text: currentText))
          }
          vc.autoDomainListView.arrangedSubviews.forEach { $0.isHidden = false }
        }
      })
      .disposed(by: disposeBag)

    output.emailText
      .drive(emailTextField.rx.text)
      .disposed(by: disposeBag)
  }
}
