//
//  HeightVM.swift
//  MyPage
//
//  Created by Kanghos on 7/22/24.
//

import Foundation

import Core
import RxSwift
import RxCocoa
import DSKit
import MyPageInterface
import Domain

public protocol BottomSheetViewModelType {
  var handler: BottomSheetHandler? { get set }
  var onDismiss: (() -> Void)? { get set }
  var isRemoveAvailable: Bool { get }
  func removeValue() -> Completable
  func didRemoveValue()
}

public extension BottomSheetViewModelType {
  var isRemoveAvailable: Bool { false }
  func removeValue() -> Completable { .empty() }
  func didRemoveValue() { }
}

final class HeightEditVM: ViewModelType, BottomSheetViewModelType {
  struct Input {
    let viewDidAppear: Driver<Void>
    let selectedItem: Driver<(row: Int, component: Int)>
    let btnTap: Signal<Void>
  }

  struct Output {
    let items: Driver<[[Int]]>
    let initialHeight: Driver<Int>
    let isBtnEnabled: Driver<Bool>
  }

  private var disposeBag = DisposeBag()
  private let initialValue: BottomSheetValueType
  private let hasInitialValue: Bool
  private let useCase: MyPageUseCaseInterface
  public var handler: BottomSheetHandler?
  public var onDismiss: (() -> Void)?
  public let userStore: UserStore

  var isRemoveAvailable: Bool {
    hasInitialValue
  }

  init(
    initialValue: BottomSheetValueType,
    useCase: MyPageUseCaseInterface,
    userStore: UserStore,
    hasInitialValue: Bool = true
  ) {
    self.initialValue = initialValue
    self.useCase = useCase
    self.userStore = userStore
    self.hasInitialValue = hasInitialValue
  }

  func removeValue() -> Completable {
    useCase.updateHeight(nil).asCompletable()
  }

  func didRemoveValue() {
    userStore.send(action: .height(nil))
  }

  func transform(input: Input) -> Output {
    let range = [Array(145...200)]
    let defaultValue: Int = 146
    let items = Driver<[[Int]]>.just(range)
    let isSaving = BehaviorRelay<Bool>(value: false)
    let initialHeight = Driver.just(self.initialValue)
      .compactMap {
        if case let .text(value) = $0 {
          return Int(value) ?? defaultValue
        }
        return nil
      }
    let selectedHeight = input.selectedItem
      .withLatestFrom(items) { selectedItem, array -> Int? in
        let (row, component) = selectedItem
        guard
          array.indices.contains(component),
          array[component].indices.contains(row)
        else { return nil }
        return array[component][row]
      }
      .compactMap { $0 }
    let selectedValue = Driver.merge(initialHeight, selectedHeight)
    let isBtnEnabled = Driver.combineLatest(initialHeight, selectedValue) { [hasInitialValue] initial, selected in
      hasInitialValue == false || initial != selected
    }
    
    let initialHeightIndex = Driver.zip(initialHeight, input.viewDidAppear) { height, _ in height }
      .withLatestFrom(items) { height, array -> Int in
        guard let firstRange = array.first else { return 0 }
        return firstRange.firstIndex(where: { $0 == height }) ?? firstRange.startIndex
      }
    
    input.btnTap
      .asDriver(onErrorDriveWith: .empty())
      .withLatestFrom(isBtnEnabled)
      .filter { $0 }
      .throttle(.milliseconds(500), latest: false)
      .withLatestFrom(isSaving.asDriver()) { _, isSaving in isSaving }
      .filter { $0 == false }
      .withLatestFrom(selectedValue)
      .flatMapLatest { [unowned self] height in
        isSaving.accept(true)
        return self.useCase.updateHeight(height)
          .map { _ in height }
          .asDriver { error in
            
            return .empty()
          }
          .do(onDispose: {
            isSaving.accept(false)
          })
      }
      .drive(with: self) { owner, height in
        owner.userStore.send(action: .height(height))
        owner.onDismiss?()
        owner.handler?(.text(text: "\(height)"))
      }
      .disposed(by: disposeBag)

    return Output(
      items: items,
      initialHeight: initialHeightIndex,
      isBtnEnabled: isBtnEnabled
    )
  }
}
