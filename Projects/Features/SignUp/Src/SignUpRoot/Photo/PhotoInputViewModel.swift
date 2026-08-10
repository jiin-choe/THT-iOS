//
//  PhotoInputViewModel.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//

import UIKit

import Core

import RxSwift
import RxCocoa
import SignUpInterface
import Domain

enum PhotoAlertAction {
  case edit(IndexPath)
  case delete(IndexPath)
}

final class PhotoInputViewModel: BasePenddingViewModel, ViewModelType {
  @Injected private var analytics: ProductAnalytics

  let requiredPhotoCount: Int

  var onFetchPhoto: ((PhotoPickerHandler?) -> Void)?
  var onPhotoEdit: ((TopBottomAlertHandler) -> Void)?
  var onNext: ((PendingUser) -> Void)?

  init(
    useCase: SignUpUseCaseInterface,
    pendingUser: PendingUser,
    requiredPhotoCount: Int = 2
  ) {
    self.requiredPhotoCount = PhotoRequirementPolicy.normalizedCount(requiredPhotoCount)
    super.init(useCase: useCase, pendingUser: pendingUser)
  }

  struct Input {
    let cellTap: Signal<Int>
    let nextBtnTap: Driver<Void>
  }

  struct Output {
    let images: Driver<[PhotoCellViewModel]>
    let nextBtn: Driver<Bool>
    let isDimHidden: Signal<Bool>
    let toast: Signal<String>
  }

  func transform(input: Input) -> Output {
    let user = Driver.just(self.pendingUser)
    let isDimHidden = PublishRelay<Bool>()
    let editTrigger = PublishRelay<Int>()
    let toast = PublishRelay<String>()
    let isSaving = BehaviorRelay<Bool>(value: false)

    let selectedPHResult = PublishSubject<PhotoItem>()
    let photoAlertTrigger = PublishRelay<TopBottomAction>()
    let photoAlertIndex = BehaviorRelay<Int?>(value: nil)

    let visibleSlotCount = PhotoRequirementPolicy.visibleSlotCount(
      requiredCount: requiredPhotoCount
    )
    let imageDataArray = BehaviorRelay<[PhotoCellViewModel]>(value:
      (0..<visibleSlotCount).map { index in
        PhotoCellViewModel(
          data: nil,
          cellType: index < requiredPhotoCount ? .required : .optional
        )
      }
    )

    let fetchedData = user
      .asObservable()
      .withUnretained(self)
      .observe(on: ConcurrentDispatchQueueScheduler.init(qos: .userInitiated))
      .flatMapLatest { owner, user in
        owner.useCase.fetchUserPhotos(key: user.phoneNumber, fileNames: user.photos)
          .catchAndReturn([])
          .asObservable()
      }

    fetchedData
      .withLatestFrom(imageDataArray) { dataArray, models in
        var mutable = models
        for (index, data) in dataArray.prefix(mutable.count).enumerated() {
          mutable[index].data = data
        }
        return mutable
      }
      .asDriverOnErrorJustEmpty()
      .drive(imageDataArray)
      .disposed(by: disposeBag)

    let validCellTap = input.cellTap
      .filter { imageDataArray.value.indices.contains($0) }

    validCellTap.filter { $0 < self.requiredPhotoCount }
      .emit(to: editTrigger)
      .disposed(by: disposeBag)

    validCellTap.filter { $0 >= self.requiredPhotoCount }.asObservable()
      .withLatestFrom(imageDataArray) { index, models -> (Data?, Int) in
        guard models.indices.contains(index) else { return (nil, index) }
        return (models[index].data, index)
      }
      .subscribe(with: self) { owner, value in
        let (dataOrNil, index) = value
        if dataOrNil == nil {
          editTrigger.accept(index)
          return
        }
        photoAlertIndex.accept(index)
        isDimHidden.accept(false)
        owner.onPhotoEdit? { action in
          photoAlertTrigger.accept(action)
        }
      }.disposed(by: disposeBag)

    photoAlertTrigger
      .withLatestFrom(photoAlertIndex.compactMap { $0 }) { action, index in
        (action, index)
      }
      .asSignal(onErrorSignalWith: .empty())
      .emit(onNext: { action, index in
        isDimHidden.accept(true)
        switch action {
        case .top:
          editTrigger.accept(index)
        case .bottom:
          var mutable = imageDataArray.value
          guard mutable.indices.contains(index) else { return }
          mutable[index].data = nil
          imageDataArray.accept(mutable)
        case .cancel:
          break
        }
        photoAlertIndex.accept(nil)
      })
      .disposed(by: disposeBag)

    editTrigger.asSignal()
      .emit(with: self) { owner, index in
        let handler: PhotoPickerHandler? = { item in
          selectedPHResult.onNext(item)
        }
        owner.analytics.track(.permissionPromptViewed(permission: "photo_library", source: "signup_photo"))
        owner.onFetchPhoto?(handler)
      }.disposed(by: disposeBag)

    let data = selectedPHResult
      .withUnretained(self)
      .flatMapLatest { owner, asset -> Observable<Data> in
        owner.useCase.processImage(asset)
          .do(onSuccess: { _ in
            owner.analytics.track(.permissionResult(permission: "photo_library", result: "success", source: "signup_photo"))
          })
          .asObservable()
          .catch { _ in
            owner.analytics.track(.permissionResult(permission: "photo_library", result: "failed", source: "signup_photo"))
            owner.analytics.track(.signupStepError(step: "photo", reason: "image_processing_failed"))
            toast.accept("사진을 불러오지 못했어요. 다른 사진으로 다시 시도해주세요.")
            return .empty()
          }
      }

    data
      .withLatestFrom(editTrigger.asObservable()) { data, index in
      var mutable = imageDataArray.value
      guard mutable.indices.contains(index) else { return mutable }
      mutable[index].data = data
      return mutable
    }.bind(to: imageDataArray)
      .disposed(by: disposeBag)

    let nextBtnStatus = imageDataArray
      .map { [requiredPhotoCount] array in
        PhotoRequirementPolicy.canContinue(
          images: array.map(\.data),
          requiredCount: requiredPhotoCount
        )
      }
      .asDriver(onErrorJustReturn: false)

    input.nextBtnTap
      .withLatestFrom(nextBtnStatus)
      .filter { $0 }
      .throttle(.milliseconds(400), latest: false)
      .asObservable()
      .withLatestFrom(isSaving.asObservable()) { _, isSaving in isSaving }
      .filter { $0 == false }
      .withLatestFrom(imageDataArray.map { $0.compactMap { $0.data }})
      .withUnretained(self)
      .observe(on: ConcurrentDispatchQueueScheduler.init(qos: .userInitiated))
      .flatMapLatest { owner, datas in
        isSaving.accept(true)
        return owner.useCase.saveUserPhotos(owner.pendingUser, datas: datas)
          .asObservable()
          .catch({ error in
            owner.analytics.track(.signupStepError(step: "photo", reason: "photo_upload_failed"))
            toast.accept("사진 저장에 실패했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          })
          .do(onDispose: {
            isSaving.accept(false)
          })
      }
      .asDriverOnErrorJustEmpty()
      .drive(with: self) { owner, user in
        owner.onNext?(user)
      }.disposed(by: disposeBag)

    return Output(
      images: imageDataArray.asDriver(),
      nextBtn: nextBtnStatus,
      isDimHidden: isDimHidden.asSignal(),
      toast: toast.asSignal()
    )
  }
}
