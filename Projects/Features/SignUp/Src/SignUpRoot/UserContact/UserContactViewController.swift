//
//  UserContactViewController.swift
//  SignUpInterface
//
//  Created by kangho lee on 5/2/24.
//

import UIKit
import DSKit

final class UserContactViewController: BaseSignUpVC<UserContactViewModel>, StageProgressable {
  var stage: Float = 14
  typealias Action = ViewModel.Action
  
  private let mainView = UserContactView()
  
  override func loadView() {
    self.view = mainView
  }
  
  override func bindViewModel() {
    let block = mainView.blockBtn.rx.tap
      .asDriver()
      .map { Action.block }

    let skip = mainView.layterBtn.rx.tap
      .asDriver()
      .map { Action.skip }
    let actiontrigger = Driver.merge(block, skip)
    let input = ViewModel.Input(actionTrigger: actiontrigger)
    let output = viewModel.transform(input: input)
    
    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)

    output.buttonEnabled
      .drive(with: self) { owner, isEnabled in
        owner.mainView.blockBtn.isEnabled = isEnabled
        owner.mainView.layterBtn.isEnabled = isEnabled
        owner.mainView.blockBtn.alpha = isEnabled ? 1 : 0.5
        owner.mainView.layterBtn.alpha = isEnabled ? 1 : 0.5
      }
      .disposed(by: disposeBag)
  }
}
