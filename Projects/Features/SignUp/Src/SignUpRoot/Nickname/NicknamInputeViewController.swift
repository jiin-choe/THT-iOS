//
//  PhoneCertificationViewController.swift
//  DSKit
//
//  Created by Hoo's MacBookPro on 2023/08/03.
//

import UIKit

import DSKit

final class  NicknameInputViewController: BaseSignUpVC<NicknameInputViewModel>, StageProgressable {
  fileprivate let mainView = NicknameView()
  var stage: Float = 3
  private let progress: CGFloat
  private let requiredProgressStep: ShortSignUpProgressStep?
  private let showsResumeNotice: Bool

  init(
    viewModel: NicknameInputViewModel,
    progress: CGFloat = SignUpProgressStep.nickname,
    requiredProgressStep: ShortSignUpProgressStep? = nil,
    showsResumeNotice: Bool = false
  ) {
    self.progress = progress
    self.requiredProgressStep = requiredProgressStep
    self.showsResumeNotice = showsResumeNotice
    super.init(viewModel: viewModel)
  }

  override func loadView() {
    mainView.setProgress(
      progress,
      requiredStep: requiredProgressStep,
      showsResumeNotice: showsResumeNotice
    )
    self.view = mainView
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    mainView.nicknameInputField.becomeFirstResponder()
  }

  override func bindViewModel() {
    let input = NicknameInputViewModel.Input(
      nickname: mainView.nicknameInputField.rx.text.asDriver(),
      nextBtn: mainView.nextBtn.rx.tap.asDriver()
    )

    let output = viewModel.transform(input: input)
    
    output.errorField
      .drive(with: self, onNext: { owner, message in
        owner.mainView.nicknameInputField.send(action: TFFilledField.Action.error(message: message))
      })
      .disposed(by: disposeBag)
    
    output.validate
      .drive(mainView.nextBtn.rx.buttonStatus)
      .disposed(by: disposeBag)

    output.initialValue
      .map { $0 ?? "" }
      .drive(mainView.nicknameInputField.rx.text)
      .disposed(by: disposeBag)
  }
}
