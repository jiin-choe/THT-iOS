//
//  PhoneNumberAuthVC.swift
//  Auth
//
//  Created by Kanghos on 12/16/24.
//

import UIKit

import DSKit
import AuthInterface

public final class PhoneNumberAuthVC: TFBaseViewController {
  public typealias ViewModel = PhoneNumberAuthVM

  private lazy var codeInputView = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral700.color
  }

  private(set) lazy var blurView: UIVisualEffectView = {
    let effect = UIBlurEffect(style: .regular)
    let visualEffectView = UIVisualEffectView(effect: effect)
    return visualEffectView
  }()

  private lazy var titleLabel = UILabel().then {
    $0.text = "인증 코드 입력"
    $0.font = UIFontMetrics(forTextStyle: .title1).scaledFont(
      for: .thtH1B,
      maximumPointSize: 42
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
    $0.textColor = DSKitAsset.Color.neutral50.color
  }

  private lazy var codeInputDescLabel = UILabel().then {
    $0.numberOfLines = 0
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(
      for: .thtSubTitle1R,
      maximumPointSize: 28
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral400.color
  }

  private lazy var timerLabel = UILabel().then {
    $0.text = "00:00"
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(
      for: .thtSubTitle1R,
      maximumPointSize: 24
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.error.color
    $0.accessibilityLabel = "인증 코드 남은 시간"
  }

  private lazy var codeInputTextField = TFPinField().then {
    $0.updateAppearance { style in
      style.textColor = DSKitAsset.Color.primary500.color
      style.font = UIFont(name: "Menlo-Bold", size: 30)!//UIFont.thtH1B
      style.backActiveColor = DSKitAsset.Color.neutral300.color
      style.backBorderColor = DSKitAsset.Color.neutral300.color
      style.backFocusColor = DSKitAsset.Color.neutral300.color

      style.tokenFocusColor = .clear

      style.tokenColor = .clear
      style.backColor = DSKitAsset.Color.neutral300.color
      style.backBorderWidth = 0
      style.kerning = 35
      style.backOffset = 15
    }

    $0.autocorrectionType = .no
    $0.spellCheckingType = .no
    $0.text = ""
    $0.accessibilityLabel = "인증 코드 6자리"
  }

  private lazy var codeInputErrDesc = UILabel().then {
    $0.isHidden = true
    $0.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(
      for: .thtCaption1R,
      maximumPointSize: 22
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
    $0.text = "인증 코드를 다시 확인해 주세요."
    $0.textColor = DSKitAsset.Color.error.color
  }

  private lazy var resendButton = TFTextButton(title: "인증 코드 다시 받기")

  private lazy var successPopup = SuccessCertificationView().then {
    $0.isHidden = true
  }

  private let viewModel: ViewModel

  public init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init()
  }

  public override func navigationSetting() {
    navigationController?.setNavigationBarHidden(true, animated: false)
    setBackButton()
  }

  public override func makeUI() {
    [codeInputView, blurView, successPopup].forEach {
      view.addSubview($0)
    }

    [titleLabel, codeInputDescLabel,
     timerLabel, codeInputTextField,
     resendButton, codeInputErrDesc]
      .forEach { codeInputView.addSubview($0) }

    codeInputTextField.updateProperties { properties in
      properties.keyboardType = UIKeyboardType.numberPad
    }

    codeInputView.snp.makeConstraints {
      $0.top.bottom.equalTo(view.safeAreaLayoutGuide).offset(56.adjustedH)
      $0.leading.trailing.equalToSuperview()
    }

    successPopup.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.width.equalTo(310.adjusted)
      $0.height.equalTo(450.adjustedH)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(78.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(38.adjustedH)
    }

    codeInputDescLabel.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.top.equalTo(titleLabel.snp.bottom).offset(18.adjustedH)
    }

    timerLabel.snp.makeConstraints {
      $0.leading.equalTo(titleLabel)
      $0.top.equalTo(codeInputDescLabel.snp.bottom).offset(8.adjustedH)
    }

    codeInputTextField.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.top.equalTo(timerLabel.snp.bottom).offset(24.adjustedH)
      $0.height.greaterThanOrEqualTo(40)
    }

    codeInputErrDesc.snp.makeConstraints {
      $0.top.equalTo(codeInputTextField.snp.bottom).offset(10)
      $0.leading.trailing.equalTo(titleLabel)
    }

    resendButton.snp.makeConstraints {
      $0.top.equalTo(codeInputErrDesc.snp.bottom).offset(10.adjustedH)
      $0.leading.equalTo(titleLabel)
      $0.height.lessThanOrEqualTo(50)
    }
  }

  public override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)

    blurView.alpha = 0
    successPopup.isHidden = true
    codeInputTextField.text = ""
  }

  public override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)

    codeInputTextField.becomeFirstResponder()
  }

  public override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()

    blurView.frame = self.view.bounds
  }

  public override func bindViewModel() {
    let publishSubject = PublishSubject<String>()
    let animationFinish = PublishRelay<Void>()

    codeInputTextField.didFinish = { [weak self] code in
      if code.count < 6 {
        self?.codeInputErrDesc.isHidden = true
      }
      publishSubject.onNext(code)
    }

    let sendButtonTap = resendButton.rx.tap.asSignal()
      .do(onNext: { [weak self] in
        self?.codeInputTextField.text = ""
        self?.codeInputTextField.setNeedsDisplay()
        self?.codeInputErrDesc.isHidden = true
      })

    let input = ViewModel.Input(
      trigger: .merge(
        rx.viewWillAppear.asSignal().map { _ in },
        sendButtonTap
      ),
      codeInput: publishSubject.asDriverOnErrorJustEmpty(),
      finishAnimationTrigger: animationFinish.asSignal()
    )

    let output = viewModel.transform(input: input)

    output.description
      .bind(to: codeInputDescLabel.rx.text)
      .disposed(by: disposeBag)

    output.timestamp
      .asDriver(onErrorJustReturn: "")
      .drive(with: self) { owner, timestamp in
        owner.timerLabel.text = timestamp
        owner.timerLabel.accessibilityValue = timestamp
      }
      .disposed(by: disposeBag)

    output.toast
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)

    output.resendEnabled
      .asDriver(onErrorJustReturn: false)
      .drive(with: self) { owner, isEnabled in
        owner.resendButton.isEnabled = isEnabled
        owner.resendButton.alpha = isEnabled ? 1 : 0.45
      }
      .disposed(by: disposeBag)

    output.isCertificated
      .asDriver(onErrorJustReturn: false)
      .drive(with: self) { owner, isCertificated in
        owner.blurView.isHidden = !isCertificated
        owner.successPopup.isHidden = !isCertificated
        if isCertificated {
          owner.codeInputErrDesc.isHidden = true
          owner.codeInputTextField.resignFirstResponder()
          owner.successPopup.animationPlay {
            animationFinish.accept(())
          }
        } else {
          owner.codeInputErrDesc.isHidden = false
          owner.codeInputTextField.onError()
        }
      }
      .disposed(by: disposeBag)

#if DEBUG
    if ProcessInfo.processInfo.arguments.contains("--qa-phone-auth-error") {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        publishSubject.onNext("000000")
      }
    } else if ProcessInfo.processInfo.arguments.contains("--qa-phone-auth-success") {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        publishSubject.onNext("123456")
      }
    }
#endif
  }
}
