//
//  HeightEditVC.swift
//  MyPage
//
//  Created by Kanghos on 7/22/24.
//

import UIKit

import DSKit

import RxSwift
import RxCocoa

final class HeightEditVC: TFBaseViewController {
  typealias ViewModel = HeightEditVM
  private let viewModel: ViewModel
  lazy var titleLabel = UILabel.setH4TargetBold(text: "키를 입력해주세요.", target: "키")
  lazy var singlePicker = UIPickerView()
  lazy var nextBtn = CTAButton(btnTitle: "수정하기", initialStatus: false)
  private lazy var removeButton = OptionalProfileRemovalUX.makeButton()

  init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init()
  }

  override func makeUI() {
    self.navigationController?.navigationBar.isHidden = true
    self.view.backgroundColor = DSKitAsset.Color.neutral600.color
    self.view.addSubviews(titleLabel, singlePicker, nextBtn)
    titleLabel.numberOfLines = 0
    if viewModel.isRemoveAvailable {
      view.addSubview(removeButton)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(32.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(38.adjusted)
    }

    singlePicker.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(54.adjustedH)
    }

    if viewModel.isRemoveAvailable {
      removeButton.snp.makeConstraints {
        $0.top.equalTo(nextBtn.snp.bottom).offset(12)
        $0.leading.trailing.equalTo(nextBtn)
        $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top).offset(-24.adjustedH)
        $0.height.greaterThanOrEqualTo(48)
      }
    } else {
      nextBtn.snp.makeConstraints {
        $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top).offset(-24.adjustedH)
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    singlePicker.drawSelectedSingleLine()
    singlePicker.drawFixcedLabel(text: "cm")
  }

  override func bindViewModel() {
    let itemSelected = singlePicker.rx.itemSelected.asDriver()
    let btnTap = nextBtn.rx.tap.asSignal()
    let input = ViewModel.Input(
      viewDidAppear: self.rx.viewDidAppear.asDriver().mapToVoid(),
      selectedItem: itemSelected,
      btnTap: btnTap
    )
    let output = viewModel.transform(input: input)
    
    output.items.drive(singlePicker.rx.items(adapter: PickerViewViewAdapter()))
      .disposed(by: disposeBag)
    
    output.initialHeight
      .drive(with: self) { owner, index in
        owner.singlePicker.selectRow(index, inComponent: 0, animated: true)
        owner.singlePicker.delegate?.pickerView?(owner.singlePicker, didSelectRow: index, inComponent: 0)
      }.disposed(by: disposeBag)
    
    output.isBtnEnabled
      .drive(nextBtn.rx.buttonStatus)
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
          viewModel.handler?(.text(text: ""))
          viewModel.onDismiss?()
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
  }
}
