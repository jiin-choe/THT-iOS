//
//  TFBaseEmojiEditVM.swift
//  MyPage
//
//  Created by kangho lee on 7/24/24.
//

import Foundation
import DSKit

import RxSwift
import RxCocoa

import Domain
import MyPageInterface

public protocol EmojiPropertyType {
  var emojiCode: String { get }
}

public protocol CVEmojiOutputType {
  associatedtype ModelType: Hashable, EmojiPropertyType
  typealias ItemVM = InputTagItemViewModel
  var items: Driver<[ItemVM]> { get }
  var isBtnEnabled: Driver<Bool> { get }
  var errorMessage: Driver<String> { get }
}

protocol FetchEmojiProtocol {
  func fetch(initial: [Int]) -> Driver<[Domain.InputTagItemViewModel]>
}

protocol EmojiSendable {
  func send(item: [EmojiType])
}

public protocol CVEmojiPickerVMType: ViewModelType, BottomSheetViewModelType where Input: CVInputType, Output: CVEmojiOutputType { }

enum OptionalProfileSelectionPolicy {
  static func canSave(initial: [Int], current: [Int]) -> Bool {
    (1...3).contains(current.count) && Set(initial) != Set(current)
  }
}

open class TFBaseEmojiEditVM: CVEmojiPickerVMType, FetchEmojiProtocol, EmojiSendable, BottomSheetViewModelType {
  public typealias ItemVMType = InputTagItemViewModel


  private var disposeBag = DisposeBag()
  
  private let initialValue: BottomSheetValueType
  let useCase: UserDomainUseCaseInterface
  let profileUseCase: MyPageUseCaseInterface
  let userStore: UserStore

  public var onDismiss: (() -> Void)?
  public var handler: BottomSheetHandler?

  public init(
    initialValue: BottomSheetValueType,
    useCase: UserDomainUseCaseInterface,
    profileUseCase: MyPageUseCaseInterface,
    userStore: UserStore
  ) {
    self.initialValue = initialValue
    self.useCase = useCase
    self.profileUseCase = profileUseCase
    self.userStore = userStore
  }

  private var initialIDs: [Int] {
    guard case let .text(value) = initialValue else { return [] }
    return value.components(separatedBy: ",").compactMap(Int.init)
  }

  public var isRemoveAvailable: Bool {
    initialIDs.isEmpty == false
  }

  public func removeValue() -> Completable {
    persist(item: []).asCompletable()
  }

  public func didRemoveValue() {
    send(item: [])
  }

  public struct Input: CVInputType {
    public let selectedItem: Driver<Int>
    public let btnTap: Signal<Void>
    public init(selectedItem: Driver<Int>, btnTap: Signal<Void>) {
      self.selectedItem = selectedItem
      self.btnTap = btnTap
    }
  }
  
  public struct Output: CVEmojiOutputType {
    public typealias ModelType = Domain.EmojiType
    
    public let items: Driver<[ItemVMType]>
    public let isBtnEnabled: Driver<Bool>
    public let errorMessage: Driver<String>
  }
  
  public func transform(input: Input) -> Output {
    let snapshot = BehaviorRelay<[ItemVMType]>(value: [])
    let queue = BehaviorRelay(value: Queue<ItemVMType>(maxSize: 3))
    let isSaving = BehaviorRelay<Bool>(value: false)
    let errorMessage = PublishSubject<String>()
    let chips = snapshot.asDriver()
    let selectedItems = queue.asDriver()

    let initialValue = Driver.just(self.initialValue)
      .compactMap {
      if case let .text(value) = $0 {
        return value.components(separatedBy: ",").compactMap { Int($0) }
      }
      return nil
    }

    let emoji = initialValue
      .flatMapLatest(with: self) { owner, initial in
        owner.fetch(initial: initial)
      }

    emoji.map { $0.filter { $0.isSelected } }
      .withLatestFrom(selectedItems) { selected, queue in
        var queue = queue
        selected.forEach { queue.enqueue($0) }
        return queue
      }.drive(queue)
      .disposed(by: disposeBag)

    emoji
      .drive(snapshot)
      .disposed(by: disposeBag)
    
    input.selectedItem
      .withLatestFrom(chips) { index, array in
        array.indices.contains(index) ? array[index] : nil
      }
      .compactMap { $0 }
      .withLatestFrom(selectedItems) { item, queue in
        var queue = queue
        queue.enqueue(item)
        return queue
      }.drive(queue)
      .disposed(by: disposeBag)
    
    selectedItems
      .withLatestFrom(chips) { queue, chips in
        var mutable = chips.map {
          var item = $0
          item.isSelected = false
          return item
        }
        queue.current().forEach { element in
          if let index = mutable.firstIndex(of: element) {
            mutable[index].isSelected = true
          }
        }
        return mutable
      }.drive(snapshot)
      .disposed(by: disposeBag)
    
    let initialSet = initialValue.map { $0 }
    let currentSet = selectedItems.map { $0.current().map(\.emojiType.idx) }

    let diffValidate = Driver.combineLatest(currentSet, initialSet) {
      OptionalProfileSelectionPolicy.canSave(initial: $1, current: $0)
    }
      .startWith(false)
    
    let isNextBtnEnabled = diffValidate

    input.btnTap
      .asDriver(onErrorDriveWith: .empty())
      .throttle(.milliseconds(500), latest: false)
      .withLatestFrom(isNextBtnEnabled)
      .filter { $0 }
      .withLatestFrom(isSaving.asDriver()) { _, isSaving in isSaving }
      .filter { $0 == false }
      .withLatestFrom(chips.asDriver()) { _, chips in
        chips.filter { $0.isSelected }
          .map(\.emojiType)
      }
      .flatMapLatest(with: self) { owner, chips in
        owner.persist(item: chips)
          .do(
            onSubscribe: { isSaving.accept(true) },
            onDispose: { isSaving.accept(false) }
          )
          .map { chips }
          .asDriver { _ in
            errorMessage.onNext("선택 정보를 저장하지 못했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          }
      }
      .drive(with: self, onNext: { owner, chips in
        owner.send(item: chips)
        owner.onDismiss?()
      })
      .disposed(by: disposeBag)
    
    return Output(
      items: chips.asDriver(),
      isBtnEnabled: isNextBtnEnabled,
      errorMessage: errorMessage.asDriverOnErrorJustEmpty()
    )
  }
  
  func fetch(initial: [Int]) -> Driver<[ItemVMType]> {
    return .just([])
  }

  func send(item: [EmojiType]) {
    return
  }

  func persist(item: [EmojiType]) -> Single<Void> {
    .just(())
  }
}
