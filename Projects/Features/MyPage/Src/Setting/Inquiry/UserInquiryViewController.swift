//
//  InquiryViewController.swift
//  MyPage
//
//  Created by kangho lee on 7/27/25.
//

import UIKit
import DSKit

public final class UserInquiryViewController: TFBaseViewController {
  public typealias ViewModel = UserInquiryViewModel
  private let mainView = UserInquiryView()

  private let viewModel: ViewModel

  public init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init()
  }

  public override func loadView() {
    self.view = mainView
  }

  public override var backButton: UIButton {
    mainView.headerView.backButton
  }

  public override func navigationSetting() {
//    super.navigationSetting()
//    navigationController?.setNavigationBarHidden(true, animated: false)
  }

  public override func bindViewModel() {
    view.rx.tapGesture()
      .when(.recognized)
      .subscribe(onNext: { [weak self] tap in
        guard let self else { return }
        tap.cancelsTouchesInView = false
        let location = tap.location(in: self.view)
        let touchedView = view.hitTest(location, with: nil)
        if !(touchedView is TFBaseTextView || touchedView is TFBaseField) {
          view.endEditing(true)
        }
      })
      .disposed(by: disposeBag)

    let backTrigger = Signal.merge(mainView.cardView.backBtn.rx.tap.asSignal(), backButton.rx.tap.asSignal())

    let input = ViewModel.Input(
      viewDidLoad: rx.viewDidLoad.asSignal(),
      email: mainView.emailField.rx.text.orEmpty.asDriver(),
      content: mainView.textView.rx.text.orEmpty.asDriver(),
      btnTap: mainView.nextBtn.rx.tap.asSignal(),
      policyTap: mainView.policyBtn.rx.isSelected.asSignal().map { _ in },
      cardBtnTap: backTrigger)

    let output = viewModel.transform(input: input)

    output.isBtnEnabled
      .drive(mainView.nextBtn.rx.buttonStatus, mainView.nextBtn.rx.isEnabled)
      .disposed(by: disposeBag)

    output.isSubmitting
      .drive(with: self) { owner, submitting in
        owner.mainView.setSubmitting(submitting)
      }
      .disposed(by: disposeBag)

    output.isEmailReplyEnabled
      .drive(with: self) { owner, enabled in
        owner.mainView.setEmailReplyEnabled(enabled)
      }
      .disposed(by: disposeBag)

    output.contentCount
      .drive(with: self) { owner, count in
        owner.mainView.setContentCount(count)
      }
      .disposed(by: disposeBag)
    output.showCard
      .emit(with: self) { owner, emailReplyEnabled in
        owner.mainView.showCompletion(emailReplyEnabled: emailReplyEnabled)
        owner.mainView.cardView.transform = CGAffineTransform(translationX: 0, y: 10).scaledBy(x: 1.1, y: 1.1)
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut) {
          owner.mainView.cardView.transform = .identity
        }
      }.disposed(by: disposeBag)

    output.emailValidateMessage
      .drive(with: self) { owner, message in
        owner.mainView.setEmailValidationMessage(message)
      }
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)
  }
}
