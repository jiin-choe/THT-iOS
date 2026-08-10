import XCTest

import Domain
import RxCocoa
import RxSwift

@testable import MyPage

final class MyPageLegalDocumentTest: XCTestCase {
  func testKindsUseStableServerKeys() {
    XCTAssertEqual(LegalDocumentKind.serviceTerms.agreementName, "serviceUseAgree")
    XCTAssertEqual(LegalDocumentKind.privacyPolicy.agreementName, "personalPrivacyInfoAgree")
    XCTAssertEqual(LegalDocumentKind.locationTerms.agreementName, "locationServiceAgree")
    XCTAssertEqual(LegalDocumentKind(displayTitle: "개인정보 처리방침"), .privacyPolicy)
  }

  func testDocumentRequiresMatchingKeyAndTrustedHTTPSURL() {
    XCTAssertNotNil(makeDocument())
    XCTAssertNil(makeDocument(name: "marketingAgree"))
    [
      "",
      "http://legal.example.test/privacy",
      "javascript:alert(1)",
      "https://",
      "https://user:pass@legal.example.test/privacy"
    ].forEach { link in
      XCTAssertNil(makeDocument(link: link))
    }
  }

  func testOriginPolicyAllowsOnlySameHTTPSHostAndPort() {
    let source = URL(string: "https://legal.example.test/privacy/v3")!
    XCTAssertTrue(LegalDocumentURLPolicy.isSameHTTPSOrigin(
      URL(string: "https://legal.example.test/terms/v4")!,
      as: source
    ))
    XCTAssertFalse(LegalDocumentURLPolicy.isSameHTTPSOrigin(
      URL(string: "https://other.example.test/privacy/v3")!,
      as: source
    ))
    XCTAssertFalse(LegalDocumentURLPolicy.isSameHTTPSOrigin(
      URL(string: "https://legal.example.test:444/privacy/v3")!,
      as: source
    ))
  }

  func testUnavailableDocumentFailsClosedAndRetryCanRecover() {
    var results: [Result<LegalDocument, Error>] = [
      .failure(LegalDocumentError.documentUnavailable),
      .success(makeDocument()!)
    ]
    let viewModel = LegalDocumentViewModel(kind: .privacyPolicy) {
      Single.create { observer in
        observer(results.removeFirst())
        return Disposables.create()
      }
    }
    let initial = PublishRelay<Void>()
    let retry = PublishRelay<Void>()
    var states: [LegalDocumentLoadState] = []
    let disposeBag = DisposeBag()
    viewModel.transform(input: .init(
      initialTrigger: initial.asDriver(onErrorDriveWith: .empty()),
      retryTrigger: retry.asSignal()
    )).state
      .drive(onNext: { states.append($0) })
      .disposed(by: disposeBag)

    initial.accept(())
    drainMainQueue()
    guard case .unavailable = states.last else {
      return XCTFail("신뢰할 문서가 없으면 열기 불가 상태여야 합니다.")
    }

    retry.accept(())
    drainMainQueue()
    guard case let .loaded(document) = states.last else {
      return XCTFail("재시도 성공 시 검증된 문서를 전달해야 합니다.")
    }
    XCTAssertEqual(document.kind, .privacyPolicy)
  }

  private func makeDocument(
    name: String = LegalDocumentKind.privacyPolicy.agreementName,
    link: String = "https://legal.example.test/privacy/preview-2026-08-10.1"
  ) -> LegalDocument? {
    LegalDocument(
      AgreementElement(
        name: name,
        subject: "개인정보 처리방침",
        isRequired: true,
        description: nil,
        detailLink: link,
        documentVersion: "preview-2026-08-10.1",
        locale: "ko-KR"
      ),
      kind: .privacyPolicy
    )
  }

  private func drainMainQueue() {
    RunLoop.main.run(until: Date().addingTimeInterval(0.03))
  }
}
