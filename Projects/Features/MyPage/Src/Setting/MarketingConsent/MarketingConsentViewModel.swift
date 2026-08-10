import Core
import Domain
import Foundation
import RxCocoa
import RxSwift

enum MarketingConsentLoadState: Equatable {
  case loading
  case loaded
  case unavailable(String)
  case error(String)
}

struct MarketingConsentContent: Equatable {
  let title: String
  let description: String?
  let versionText: String
  let isAgreed: Bool
}

public final class MarketingConsentViewModel: ViewModelType {
  typealias Fetch = () -> Single<MarketingConsentSetting>
  typealias Save = (MarketingConsentUpdate) -> Completable
  typealias MutationIDProvider = () -> String

  var onDocument: ((URL) -> Void)?

  private let fetch: Fetch
  private let save: Save
  private let mutationIDProvider: MutationIDProvider
  private let initialDraftMutation: Bool?
  private var disposeBag = DisposeBag()

  init(myPageUseCase: MyPageUseCaseInterface) {
    fetch = myPageUseCase.fetchMarketingConsentSetting
    save = myPageUseCase.saveMarketingConsent
    mutationIDProvider = { UUID().uuidString }
    initialDraftMutation = nil
  }

  init(
    fetch: @escaping Fetch,
    save: @escaping Save,
    mutationIDProvider: @escaping MutationIDProvider = { UUID().uuidString },
    initialDraftMutation: Bool? = nil
  ) {
    self.fetch = fetch
    self.save = save
    self.mutationIDProvider = mutationIDProvider
    self.initialDraftMutation = initialDraftMutation
  }

  public func transform(input: Input) -> Output {
    let persisted = BehaviorRelay<MarketingConsentSetting?>(value: nil)
    let draftValue = BehaviorRelay<Bool?>(value: nil)
    let loadState = BehaviorRelay<MarketingConsentLoadState>(value: .loading)
    let isSaving = BehaviorRelay<Bool>(value: false)
    let toast = PublishRelay<String>()
    var pendingMutationID: String?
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
          draftValue.accept(self.initialDraftMutation ?? setting.isAgreed)
          pendingMutationID = self.initialDraftMutation == nil ? nil : self.mutationIDProvider()
          loadState.accept(.loaded)
        } onFailure: { error in
          isLoading = false
          persisted.accept(nil)
          draftValue.accept(nil)
          pendingMutationID = nil

          if error as? MarketingConsentError == .documentUnavailable {
            loadState.accept(.unavailable("최신 동의 문서를 확인할 수 없어 지금은 설정을 변경할 수 없어요."))
          } else {
            loadState.accept(.error("마케팅 수신 설정을 불러오지 못했어요."))
          }
        }
        .disposed(by: disposeBag)
    }

    input.initialTrigger
      .drive(onNext: load)
      .disposed(by: disposeBag)

    input.retryTrigger
      .emit(onNext: load)
      .disposed(by: disposeBag)

    input.consentChanged
      .emit(onNext: { value in
        guard
          isSaving.value == false,
          let current = persisted.value,
          draftValue.value != nil
        else { return }

        draftValue.accept(value)
        if value == current.isAgreed {
          pendingMutationID = nil
        } else if pendingMutationID == nil {
          pendingMutationID = self.mutationIDProvider()
        }
      })
      .disposed(by: disposeBag)

    input.documentTrigger
      .emit(onNext: { [weak self] in
        guard let url = persisted.value?.document.detailURL else { return }
        self?.onDocument?(url)
      })
      .disposed(by: disposeBag)

    input.saveTrigger
      .emit(onNext: { [weak self] in
        guard
          let self,
          isSaving.value == false,
          let current = persisted.value,
          let draft = draftValue.value,
          draft != current.isAgreed
        else { return }

        let mutationID = pendingMutationID ?? self.mutationIDProvider()
        pendingMutationID = mutationID
        let update = MarketingConsentUpdate(
          isAgreed: draft,
          documentVersion: current.document.documentVersion,
          locale: current.document.locale,
          mutationID: mutationID
        )

        isSaving.accept(true)
        self.save(update)
          .observe(on: MainScheduler.instance)
          .subscribe {
            persisted.accept(MarketingConsentSetting(isAgreed: draft, document: current.document))
            draftValue.accept(draft)
            pendingMutationID = nil
            isSaving.accept(false)
            toast.accept(draft ? "마케팅 정보 수신에 동의했어요." : "마케팅 정보 수신 동의를 철회했어요.")
          } onError: { _ in
            isSaving.accept(false)
            toast.accept("변경하지 못했어요. 선택한 값은 화면에 유지됩니다.")
          }
          .disposed(by: self.disposeBag)
      })
      .disposed(by: disposeBag)

    let content = Driver.combineLatest(
      persisted.asDriver(),
      draftValue.asDriver()
    ) { setting, draft -> MarketingConsentContent? in
      guard let setting, let draft else { return nil }
      let document = setting.document
      return MarketingConsentContent(
        title: document.title,
        description: document.description,
        versionText: "문서 \(document.documentVersion) · \(document.locale)",
        isAgreed: draft
      )
    }

    let isSaveEnabled = Driver.combineLatest(
      persisted.asDriver(),
      draftValue.asDriver(),
      loadState.asDriver(),
      isSaving.asDriver()
    ) { persisted, draft, state, isSaving in
      state == .loaded
        && isSaving == false
        && draft != nil
        && draft != persisted?.isAgreed
    }

    return Output(
      content: content,
      loadState: loadState.asDriver(),
      isSaveEnabled: isSaveEnabled,
      isSaving: isSaving.asDriver(),
      toast: toast.asSignal()
    )
  }
}

extension MarketingConsentViewModel {
  public struct Input {
    let initialTrigger: Driver<Void>
    let retryTrigger: Signal<Void>
    let consentChanged: Signal<Bool>
    let documentTrigger: Signal<Void>
    let saveTrigger: Signal<Void>
  }

  public struct Output {
    let content: Driver<MarketingConsentContent?>
    let loadState: Driver<MarketingConsentLoadState>
    let isSaveEnabled: Driver<Bool>
    let isSaving: Driver<Bool>
    let toast: Signal<String>
  }
}
