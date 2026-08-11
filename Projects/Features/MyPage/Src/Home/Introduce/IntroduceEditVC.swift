//
//  IntroduceVC.swift
//  MyPage
//
//  Created by Kanghos on 7/22/24.
//

import UIKit
import DSKit

final class IntroduceEditVC: TFBaseViewController {
  typealias ViewModel = IntroduceEditVM
  private let viewModel: ViewModel

  init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init()
  }

  lazy var titleLabel = UILabel().then {
    $0.text = "자기소개 를 작성해주세요"
    $0.textColor = DSKitAsset.Color.neutral400.color
    $0.asColor(targetString: "자기소개", color: DSKitAsset.Color.neutral50.color)
    $0.asFont(targetString: "자기소개", font: .thtH4B)
    $0.font = .thtH4M
  }

  lazy var textField = TFResizableTextView(
    description: "자유롭게 자기소개를 작성해주세요.",
    totalCount: 200,
    placeholder: "자기소개"
  )

  lazy var nextBtn = CTAButton(btnTitle: "수정하기", initialStatus: false)
  private lazy var removeButton = OptionalProfileRemovalUX.makeButton()

  override func makeUI() {
    self.view.backgroundColor = DSKitAsset.Color.neutral700.color
    self.view.addSubviews(titleLabel, textField, nextBtn)
    if viewModel.isRemoveAvailable {
      view.addSubview(removeButton)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(81.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(38.adjusted)
    }

    textField.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(64.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(38.adjusted)
      $0.height.equalTo(54.adjustedH)
    }

    if viewModel.isRemoveAvailable {
      removeButton.snp.makeConstraints {
        $0.top.equalTo(nextBtn.snp.bottom).offset(8)
        $0.leading.trailing.equalTo(nextBtn)
        $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top).offset(-16.adjustedH)
        $0.height.greaterThanOrEqualTo(48)
      }
    } else {
      nextBtn.snp.makeConstraints {
        $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top).offset(-24.adjustedH)
      }
    }
  }

  override func bindViewModel() {
    addKeyboardDismissGesture()

    let input = ViewModel.Input(
      text: textField.rx.text
        .asDriver(),
      nextBtnTap: nextBtn.rx.tap.asSignal())

    let output = viewModel.transform(input: input)

    output.isBtnEnabled
      .drive(nextBtn.rx.buttonStatus)
      .disposed(by: disposeBag)

    output.initialText
      .drive(textField.rx.text)
      .disposed(by: disposeBag)

    output.errorMessage
      .drive(onNext: { TFToast.shared.show(message: $0) })
      .disposed(by: disposeBag)

    guard viewModel.isRemoveAvailable else { return }
    removeButton.rx.tap
      .asSignal()
      .emit(with: self) { owner, _ in
        OptionalProfileRemovalUX.presentConfirmation(from: owner) {
          owner.removeCurrentValue()
        }
      }
      .disposed(by: disposeBag)
  }

  private func removeCurrentValue() {
    setRemovalControlsEnabled(false)
    viewModel.removeValue()
      .observe(on: MainScheduler.instance)
      .subscribe(
        onCompleted: { [weak self] in
          guard let self else { return }
          viewModel.didRemoveValue()
          viewModel.onComplete?()
          TFToast.shared.show(message: "선택 프로필에서 삭제했어요.")
        },
        onError: { [weak self] _ in
          self?.setRemovalControlsEnabled(true)
          TFToast.shared.show(message: "삭제하지 못했어요. 잠시 후 다시 시도해주세요.")
        }
      )
      .disposed(by: disposeBag)
  }

  private func setRemovalControlsEnabled(_ isEnabled: Bool) {
    removeButton.isEnabled = isEnabled
    removeButton.alpha = isEnabled ? 1 : 0.5
    nextBtn.isEnabled = isEnabled
    textField.isUserInteractionEnabled = isEnabled
  }
}
