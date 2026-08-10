import XCTest

import Domain
import RxCocoa
import RxSwift

@testable import MyPage

final class MyPageMarketingConsentTest: XCTestCase {
  func testLoadedScreenUsesVersionedOptionalDocument() {
    let harness = makeHarness(fetchResults: [.success(makeSetting())])

    harness.initial.accept(())
    drainMainQueue()

    XCTAssertEqual(harness.latestState, .loaded)
    XCTAssertEqual(harness.latestContent?.title, "마케팅 정보 수신 동의")
    XCTAssertEqual(harness.latestContent?.versionText, "문서 preview-2026-08-10.1 · ko-KR")
    XCTAssertEqual(harness.latestContent?.isAgreed, false)
    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testMissingDocumentMetadataFailsClosed() {
    let harness = makeHarness(fetchResults: [.failure(MarketingConsentError.documentUnavailable)])

    harness.initial.accept(())
    drainMainQueue()

    guard case .unavailable = harness.latestState else {
      return XCTFail("문서 메타데이터가 없으면 변경 불가 상태여야 합니다.")
    }
    XCTAssertNil(harness.latestContent)
    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testSaveIncludesDocumentEvidenceAndMutationID() {
    var requests: [MarketingConsentUpdate] = []
    let harness = makeHarness(
      fetchResults: [.success(makeSetting())],
      save: { update in
        requests.append(update)
        return .empty()
      },
      mutationIDs: ["fixed-mutation-0001"]
    )

    harness.initial.accept(())
    harness.consentChanged.accept(true)
    harness.save.accept(())
    drainMainQueue()

    XCTAssertEqual(requests, [MarketingConsentUpdate(
      isAgreed: true,
      documentVersion: "preview-2026-08-10.1",
      locale: "ko-KR",
      mutationID: "fixed-mutation-0001"
    )])
    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testFailedSaveRetriesWithSameMutationIDAndKeepsDraft() {
    var requests: [MarketingConsentUpdate] = []
    let harness = makeHarness(
      fetchResults: [.success(makeSetting())],
      save: { update in
        requests.append(update)
        return .error(MarketingConsentTestError.expected)
      },
      mutationIDs: ["stable-mutation-0001", "unexpected-mutation-0002"]
    )

    harness.initial.accept(())
    harness.consentChanged.accept(true)
    harness.save.accept(())
    drainMainQueue()
    harness.save.accept(())
    drainMainQueue()

    XCTAssertEqual(requests.map(\.mutationID), ["stable-mutation-0001", "stable-mutation-0001"])
    XCTAssertEqual(harness.latestContent?.isAgreed, true)
    XCTAssertTrue(harness.isSaveEnabled)
    XCTAssertTrue(harness.toasts.allSatisfy { $0.contains("화면에 유지") })
  }

  func testReturningToPersistedValueClearsPendingSave() {
    let harness = makeHarness(fetchResults: [.success(makeSetting())])

    harness.initial.accept(())
    harness.consentChanged.accept(true)
    XCTAssertTrue(harness.isSaveEnabled)
    harness.consentChanged.accept(false)

    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testLegalDocumentPolicyRejectsUnsafeOrCredentialedURLs() {
    XCTAssertNil(LegalDocumentURLPolicy.validatedURL(from: "http://legal.example.test/terms"))
    XCTAssertNil(LegalDocumentURLPolicy.validatedURL(from: "https://user:pass@legal.example.test/terms"))
    XCTAssertNotNil(LegalDocumentURLPolicy.validatedURL(from: "https://legal.example.test/terms"))
  }

  private func makeHarness(
    fetchResults: [Result<MarketingConsentSetting, Error>],
    save: @escaping (MarketingConsentUpdate) -> Completable = { _ in .empty() },
    mutationIDs: [String] = ["default-mutation-0001"]
  ) -> MarketingConsentHarness {
    var results = fetchResults
    var ids = mutationIDs
    let viewModel = MarketingConsentViewModel(
      fetch: {
        guard results.isEmpty == false else { return .error(MarketingConsentTestError.exhausted) }
        return Single.create { observer in
          observer(results.removeFirst())
          return Disposables.create()
        }
      },
      save: save,
      mutationIDProvider: {
        guard ids.isEmpty == false else { return "fallback-mutation-0000" }
        return ids.removeFirst()
      }
    )
    return MarketingConsentHarness(viewModel: viewModel)
  }

  private func makeSetting() -> MarketingConsentSetting {
    let agreement = AgreementElement(
      name: MarketingConsentDocument.agreementName,
      subject: "마케팅 정보 수신 동의",
      isRequired: false,
      description: "합성 미리보기 설명",
      detailLink: "https://legal.example.test/marketing/preview-2026-08-10.1",
      documentVersion: "preview-2026-08-10.1",
      locale: "ko-KR",
      effectiveAt: "2026-08-10T00:00:00Z"
    )
    return MarketingConsentSetting(
      isAgreed: false,
      document: MarketingConsentDocument(agreement)!
    )
  }

  private func drainMainQueue() {
    RunLoop.main.run(until: Date().addingTimeInterval(0.03))
  }
}

private final class MarketingConsentHarness {
  let initial = PublishRelay<Void>()
  let retry = PublishRelay<Void>()
  let consentChanged = PublishRelay<Bool>()
  let document = PublishRelay<Void>()
  let save = PublishRelay<Void>()

  private(set) var latestContent: MarketingConsentContent?
  private(set) var latestState: MarketingConsentLoadState = .loading
  private(set) var isSaveEnabled = false
  private(set) var toasts: [String] = []
  private let disposeBag = DisposeBag()

  init(viewModel: MarketingConsentViewModel) {
    let output = viewModel.transform(input: .init(
      initialTrigger: initial.asDriver(onErrorDriveWith: .empty()),
      retryTrigger: retry.asSignal(),
      consentChanged: consentChanged.asSignal(),
      documentTrigger: document.asSignal(),
      saveTrigger: save.asSignal()
    ))

    output.content
      .drive(onNext: { [weak self] in self?.latestContent = $0 })
      .disposed(by: disposeBag)

    output.loadState
      .drive(onNext: { [weak self] in self?.latestState = $0 })
      .disposed(by: disposeBag)

    output.isSaveEnabled
      .drive(onNext: { [weak self] in self?.isSaveEnabled = $0 })
      .disposed(by: disposeBag)

    output.toast
      .emit(onNext: { [weak self] in self?.toasts.append($0) })
      .disposed(by: disposeBag)
  }
}

private enum MarketingConsentTestError: Error {
  case expected
  case exhausted
}
