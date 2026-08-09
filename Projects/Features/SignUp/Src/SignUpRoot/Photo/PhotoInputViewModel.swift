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

  var onFetchPhoto: ((PhotoPickerHandler?) -> Void)?
  var onPhotoEdit: ((TopBottomAlertHandler) -> Void)?
  var onNext: ((PendingUser) -> Void)?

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

    let imageDataArray = BehaviorRelay<[PhotoCellViewModel]>(value: [
      PhotoCellViewModel(data: nil, cellType: .required),
      PhotoCellViewModel(data: nil, cellType: .required),
      PhotoCellViewModel(data: nil, cellType: .optional)
    ])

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

    validCellTap.filter { $0 < 2 }
      .emit(to: editTrigger)
      .disposed(by: disposeBag)

    validCellTap.filter { $0 == 2 }.asObservable()
      .withLatestFrom(imageDataArray) { index, models -> Data? in
        guard models.indices.contains(index) else { return nil }
        return models[index].data
      }
      .subscribe(with: self) { owner, dataOrNil in
        if dataOrNil == nil {
          editTrigger.accept(2)
          return
        }
        isDimHidden.accept(false)
        owner.onPhotoEdit? { action in
          photoAlertTrigger.accept(action)
        }
      }.disposed(by: disposeBag)

    photoAlertTrigger.asSignal()
      .emit(onNext: {
        isDimHidden.accept(true)
        switch $0 {
        case .top:
          editTrigger.accept(2)
        case .bottom:
          var mutable = imageDataArray.value
          guard mutable.indices.contains(2) else { return }
          mutable[2].data = nil
          imageDataArray.accept(mutable)
        case .cancel:
          break
        }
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
      .map { array in
        array
          .filter { $0.cellType == .required }
          .compactMap(\.data).count > 1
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
