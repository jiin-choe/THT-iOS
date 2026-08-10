//
//  PreferGenderPickerViewController.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//

import UIKit

import DSKit
import SignUpInterface

import RxSwift
import RxCocoa

final class PreferGenderPickerViewController: BaseSignUpVC<PreferGenderPickerViewModel>, StageProgressable {
  private let mainView = PreferGenderPickerView()
  var stage: Float = 5
  private let progress: CGFloat
  private let requiredProgressStep: ShortSignUpProgressStep?
  private let showsResumeNotice: Bool

  init(
    viewModel: PreferGenderPickerViewModel,
    progress: CGFloat = SignUpProgressStep.preferGender,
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

  override func bindViewModel() {
    let genderTap = self.mainView.genderPickerView
      .rx.selectedOption
      .asDriver()
      .compactMap { $0 }
      .compactMap { GenderMapper.toGender($0) }

    let input = ViewModel.Input(
      viewWillAppear: rx.viewWillAppear.mapToVoid().asDriverOnErrorJustEmpty(),
      genderTap: genderTap,
      nextBtnTap: self.mainView.nextBtn.rx.tap.asDriver()
    )

    let output = viewModel.transform(input: input)

    output.isNextBtnEnabled
      .drive(with: self) { owner, status in
        owner.mainView.nextBtn.updateColors(status: status)
      }
      .disposed(by: disposeBag)

    output.initialGender
      .drive(mainView.rx.selectedGender)
      .disposed(by: disposeBag)
  }
}
