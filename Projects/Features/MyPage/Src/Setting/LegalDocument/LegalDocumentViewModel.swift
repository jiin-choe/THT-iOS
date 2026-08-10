import Domain
import RxCocoa
import RxSwift

enum LegalDocumentLoadState: Equatable {
  case loading
  case loaded(LegalDocument)
  case unavailable(String)
  case error(String)
}

final class LegalDocumentViewModel: ViewModelType {
  typealias Fetch = () -> Single<LegalDocument>

  let kind: LegalDocumentKind
  private let fetch: Fetch
  private let disposeBag = DisposeBag()

  init(kind: LegalDocumentKind, fetch: @escaping Fetch) {
    self.kind = kind
    self.fetch = fetch
  }

  func transform(input: Input) -> Output {
    let state = BehaviorRelay<LegalDocumentLoadState>(value: .loading)
    var isLoading = false

    func load() {
      guard isLoading == false else { return }
      isLoading = true
      state.accept(.loading)

      fetch()
        .observe(on: MainScheduler.instance)
        .subscribe { document in
          isLoading = false
          state.accept(.loaded(document))
        } onFailure: { error in
          isLoading = false
          if error as? LegalDocumentError == .documentUnavailable {
            state.accept(.unavailable("현재 문서를 확인할 수 없어요. 잠시 후 다시 시도해 주세요."))
          } else {
            state.accept(.error("문서를 불러오지 못했어요. 연결 상태를 확인해 주세요."))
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

    return Output(state: state.asDriver())
  }
}

extension LegalDocumentViewModel {
  struct Input {
    let initialTrigger: Driver<Void>
    let retryTrigger: Signal<Void>
  }

  struct Output {
    let state: Driver<LegalDocumentLoadState>
  }
}
