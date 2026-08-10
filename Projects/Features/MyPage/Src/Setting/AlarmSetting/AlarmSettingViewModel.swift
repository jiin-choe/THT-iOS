//
//  AlarmSettingViewModel.swift
//  MyPage
//
//  Created by Kanghos on 6/14/24.
//

import Core
import Domain
import Foundation
import RxCocoa
import RxSwift

public final class AlarmSettingViewModel: ViewModelType {
  typealias Fetch = () -> Single<AlarmSetting>
  typealias Save = (AlarmSetting) -> Completable

  private let fetch: Fetch
  private let save: Save
  private let initialDraftMutation: ServiceAlarmType?
  private var disposeBag = DisposeBag()

  init(myPageUseCase: MyPageUseCaseInterface) {
    fetch = myPageUseCase.fetchAlarmSetting
    save = myPageUseCase.saveAlarmSetting
    initialDraftMutation = nil
  }

  init(
    fetch: @escaping Fetch,
    save: @escaping Save,
    initialDraftMutation: ServiceAlarmType? = nil
  ) {
    self.fetch = fetch
    self.save = save
    self.initialDraftMutation = initialDraftMutation
  }

  public func transform(input: Input) -> Output {
    let persisted = BehaviorRelay<AlarmSetting?>(value: nil)
    let draft = BehaviorRelay<AlarmSetting?>(value: nil)
    let loadState = BehaviorRelay<AlarmSettingLoadState>(value: .loading)
    let isSaving = BehaviorRelay<Bool>(value: false)
    let toast = PublishRelay<String>()
    var isLoading = false

    func load() {
      guard isLoading == false, isSaving.value == false else { return }
      isLoading = true
      loadState.accept(.loading)

      fetch()
        .observe(on: MainScheduler.instance)
        .subscribe { setting in
          isLoading = false
          persisted.accept(setting)
          if let initialDraftMutation = self.initialDraftMutation {
            draft.accept(setting.updating(
              initialDraftMutation,
              isEnabled: setting.isEnabled(initialDraftMutation) == false
            ))
          } else {
            draft.accept(setting)
          }
          loadState.accept(.loaded)
        } onFailure: { _ in
          isLoading = false
          loadState.accept(.error("알림 설정을 불러오지 못했어요."))
        }
        .disposed(by: disposeBag)
    }

    input.initialTrigger
      .drive(onNext: load)
      .disposed(by: disposeBag)

    input.retryTrigger
      .emit(onNext: load)
      .disposed(by: disposeBag)

    input.toggle
      .emit(onNext: { type in
        guard isSaving.value == false, let current = draft.value else { return }
        draft.accept(current.updating(type, isEnabled: current.isEnabled(type) == false))
      })
      .disposed(by: disposeBag)

    input.saveTrigger
      .emit(onNext: { [weak self] in
        guard
          let self,
          isSaving.value == false,
          let current = draft.value,
          current != persisted.value
        else { return }

        isSaving.accept(true)
        self.save(current)
          .observe(on: MainScheduler.instance)
          .subscribe {
            var saved = current
            saved.lastUpdated = Date()
            persisted.accept(saved)
            draft.accept(saved)
            isSaving.accept(false)
            toast.accept("서비스 알림 설정을 저장했어요.")
          } onError: { _ in
            isSaving.accept(false)
            toast.accept("저장하지 못했어요. 변경사항은 화면에 유지됩니다.")
          }
          .disposed(by: self.disposeBag)
      })
      .disposed(by: disposeBag)

    let items = draft
      .asDriver()
      .map { setting -> [AlarmSettingCellViewModel] in
        guard let setting else { return [] }
        return ServiceAlarmType.allCases.map { type in
          AlarmSettingCellViewModel(
            type: type,
            title: type.alarmTitle,
            secondaryTitle: type.alarmDescription,
            isOn: setting.isEnabled(type)
          )
        }
      }

    let isSaveEnabled = Driver.combineLatest(
      persisted.asDriver(),
      draft.asDriver(),
      isSaving.asDriver(),
      loadState.asDriver()
    ) { persisted, draft, isSaving, state in
      state == .loaded && isSaving == false && draft != nil && draft != persisted
    }

    return Output(
      items: items,
      loadState: loadState.asDriver(),
      isSaveEnabled: isSaveEnabled,
      isSaving: isSaving.asDriver(),
      toast: toast.asSignal()
    )
  }
}

extension AlarmSettingViewModel {
  public struct Input {
    let initialTrigger: Driver<Void>
    let retryTrigger: Signal<Void>
    let toggle: Signal<ServiceAlarmType>
    let saveTrigger: Signal<Void>
  }

  public struct Output {
    let items: Driver<[AlarmSettingCellViewModel]>
    let loadState: Driver<AlarmSettingLoadState>
    let isSaveEnabled: Driver<Bool>
    let isSaving: Driver<Bool>
    let toast: Signal<String>
  }
}
