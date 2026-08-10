import XCTest

import Domain

@testable import SignUp

final class PolicyAgreementSelectionPolicyTest: XCTestCase {
  func testRequiredBulkSelectionLeavesOptionalMarketingUnchanged() {
    let rows = makeRows(marketingSelected: false)
    let selected = PolicyAgreementSelectionPolicy.togglingRequiredAgreements(rows)

    XCTAssertTrue(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected(selected))
    XCTAssertEqual(selected.first(where: { $0.model.name == "marketingAgree" })?.isSelected, false)
  }

  func testRequiredBulkDeselectionLeavesOptionalMarketingUnchanged() {
    let selected = PolicyAgreementSelectionPolicy.togglingRequiredAgreements(
      makeRows(marketingSelected: true)
    )
    let deselected = PolicyAgreementSelectionPolicy.togglingRequiredAgreements(selected)

    XCTAssertFalse(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected(deselected))
    XCTAssertEqual(deselected.first(where: { $0.model.name == "marketingAgree" })?.isSelected, true)
  }

  func testMissingRequiredBaselineCannotContinue() {
    let rows = makeRows(marketingSelected: false)
      .filter { $0.model.name != LegalDocumentKind.locationTerms.agreementName }
      .map { row -> ServiceAgreementRowViewModel in
        var row = row
        row.isSelected = true
        return row
      }

    XCTAssertFalse(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected(rows))
  }

  func testEmptyCatalogCannotContinue() {
    XCTAssertFalse(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected([]))
  }

  func testDetailLinkMustPassHTTPSPolicy() {
    let safe = makeRow(name: "serviceUseAgree", required: true, link: "https://legal.example.test/terms")
    let unsafe = makeRow(name: "serviceUseAgree", required: true, link: "javascript:alert(1)")

    XCTAssertNotNil(PolicyAgreementSelectionPolicy.trustedDetailURL(for: safe))
    XCTAssertNil(PolicyAgreementSelectionPolicy.trustedDetailURL(for: unsafe))
  }

  func testAgreementRowsExposeRequiredAndOptionalLabels() {
    let required = makeRow(name: "serviceUseAgree", required: true)
    let optional = makeRow(name: "marketingAgree", required: false)

    XCTAssertTrue(required.displaySubject.hasPrefix("(필수)"))
    XCTAssertTrue(optional.displaySubject.hasPrefix("(선택)"))
  }

  private func makeRows(marketingSelected: Bool) -> [ServiceAgreementRowViewModel] {
    [
      makeRow(name: "serviceUseAgree", required: true),
      makeRow(name: "personalPrivacyInfoAgree", required: true),
      makeRow(name: "locationServiceAgree", required: true),
      makeRow(name: "marketingAgree", required: false, selected: marketingSelected)
    ]
  }

  private func makeRow(
    name: String,
    required: Bool,
    selected: Bool = false,
    link: String = "https://legal.example.test/document"
  ) -> ServiceAgreementRowViewModel {
    ServiceAgreementRowViewModel(
      model: AgreementElement(
        name: name,
        subject: name,
        isRequired: required,
        description: nil,
        detailLink: link
      ),
      isSelected: selected
    )
  }
}
