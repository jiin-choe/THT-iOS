//
//  SignUpCompleteViewModel.swift
//  SignUpInterface
//
//  Created by Kanghos on 5/28/24.
//

import Foundation

import Core

import RxSwift
import RxCocoa

import SignUpInterface
import AuthInterface
import Domain

final class SignUpCompleteViewModel: BasePenddingViewModel, ViewModelType {

  var onNext: (() -> Void)?

  struct Input {
    let nextBtnTap: Driver<Void>
  }

  struct Output {
    let profileImage: Driver<Data?>
  }

  func transform(input: Input) -> Output {
    let profileImage = BehaviorRelay<Data?>(value: nil)


    useCase.fetchUserPhotos(key: pendingUser.phoneNumber, fileNames: pendingUser.photos)
      .subscribe(with: self) { owner, data in
        profileImage.accept(data.first)
        owner.useCase.removePendingUserPhotos(owner.pendingUser)
      } onFailure: { owner, _ in
        profileImage.accept(nil)
        owner.useCase.removePendingUserPhotos(owner.pendingUser)
      }
      .disposed(by: disposeBag)

    input.nextBtnTap
      .throttle(.milliseconds(500), latest: false)
      .drive(with: self) { owner, _ in
        owner.onNext?()
      }
      .disposed(by: disposeBag)

    return Output(profileImage: profileImage.asDriver())
  }
}
