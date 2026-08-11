//
//  TFBaseEmojiEditVC.swift
//  MyPage
//
//  Created by kangho lee on 7/24/24.
//

import UIKit
import DSKit

import RxSwift
import RxCocoa
import MyPageInterface
import Domain

public struct AttributedTitleInfo {
  public let title: String
  public let targetText: String

  public init(title: String, targetText: String) {
    self.title = title
    self.targetText = targetText
  }
}

open class BaseEmojiEditVC<ViewModel: CVEmojiPickerVMType>: TFBaseViewController {
  typealias CellType = InputTagCollectionViewCell
  typealias ViewModel = TFBaseEmojiEditVM
  public let viewModel: ViewModel

  public var titleModel: AttributedTitleInfo {
    AttributedTitleInfo(title: "", targetText: "")
  }

  private lazy var mainView = TagPickerEditView(
    title: titleModel.title,
    targetString: titleModel.targetText,
    showsRemoval: viewModel.isRemoveAvailable
  )

  init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init()
  }

  open override func loadView() {
    self.view = mainView
  }

  open override func makeUI() {
    self.navigationController?.navigationBar.isHidden = true
  }
  
  open override func bindViewModel() {
    let itemSelected = mainView.collectionView.rx.itemSelected.asDriver().map { $0.item }
    let btnTap = mainView.nextBtn.rx.tap.asSignal()

    let input = ViewModel.Input(
      selectedItem: itemSelected,
      btnTap: btnTap
    )
    let output = viewModel.transform(input: input)
    
    output.items.drive(mainView.collectionView.rx.items(cellType: CellType.self)) { index, item, cell in
      cell.bind(item)
    }.disposed(by: disposeBag)
    
    output.isBtnEnabled
      .drive(mainView.nextBtn.rx.buttonStatus)
      .disposed(by: disposeBag)

    output.errorMessage
      .drive(onNext: { TFToast.shared.show(message: $0) })
      .disposed(by: disposeBag)

    guard viewModel.isRemoveAvailable else { return }
    mainView.removeButton.rx.tap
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
    mainView.removeButton.isEnabled = isEnabled
    mainView.removeButton.alpha = isEnabled ? 1 : 0.5
    mainView.nextBtn.isEnabled = isEnabled
    mainView.collectionView.isUserInteractionEnabled = isEnabled
  }
}
