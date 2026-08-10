//
//  PhotoInputViewController.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//

import UIKit
import PhotosUI

import DSKit

import RxSwift
import RxCocoa

final class PhotoInputViewController: BaseSignUpVC<PhotoInputViewModel>, StageProgressable {
  var stage: Float = 6
  private let progress: CGFloat
  private let requiredProgressStep: ShortSignUpProgressStep?
  private let showsResumeNotice: Bool

  init(
    viewModel: PhotoInputViewModel,
    progress: CGFloat = SignUpProgressStep.photo,
    requiredProgressStep: ShortSignUpProgressStep? = nil,
    showsResumeNotice: Bool = false
  ) {
    self.progress = progress
    self.requiredProgressStep = requiredProgressStep
    self.showsResumeNotice = showsResumeNotice
    super.init(viewModel: viewModel)
  }

  var dataSource: DataSource!
  private(set) lazy var mainView = PhotoInputView(
    requiredPhotoCount: viewModel.requiredPhotoCount
  )

  override func loadView() {
    mainView.setProgress(
      progress,
      requiredStep: requiredProgressStep,
      showsResumeNotice: showsResumeNotice
    )
    self.view = mainView
  }

  override func makeUI() {
    configureDataSource()
    mainView.photoCollectionView.backgroundColor = .clear
  }

  override func bindViewModel() {

    let cellSignal = mainView.photoCollectionView.rx.itemSelected.asSignal().map(\.item)
    let nextBtnTap = mainView.nextBtn.rx.tap.asDriver()

    let input = ViewModel.Input(
      cellTap: cellSignal,
      nextBtnTap: nextBtnTap
    )

    let output = viewModel.transform(input: input)

    output.images
      .drive(with: self) { owner, items in
        owner.updateSnapshot(items: items)
      }.disposed(by: disposeBag)
    output.nextBtn
      .drive(with: self) { owner, status in
        owner.mainView.nextBtn.updateColors(status: status)
      }
      .disposed(by: disposeBag)

    output.isDimHidden
      .emit(with: self, onNext: { owner, isHidden in
        UIView.animate(withDuration: 0.3) {
          owner.mainView.blurView.alpha = isHidden ? 0 : 1
        }
      })
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)
  }
}
