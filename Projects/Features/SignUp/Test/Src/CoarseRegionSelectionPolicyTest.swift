import XCTest

import Domain

@testable import SignUp

final class CoarseRegionSelectionPolicyTest: XCTestCase {
  func testRegionRequiresAddressAndPositiveCode() {
    XCTAssertNil(CoarseRegionOption(address: " ", regionCode: 11440))
    XCTAssertNil(CoarseRegionOption(address: "서울특별시 마포구", regionCode: 0))
    XCTAssertNotNil(CoarseRegionOption(address: "서울특별시 마포구", regionCode: 11440))
  }

  func testPreviewCatalogContainsOnlyCoarseMetadata() throws {
    XCTAssertEqual(PreviewCoarseRegionCatalog.options.count, 3)
    let mapo = try XCTUnwrap(
      PreviewCoarseRegionCatalog.options.first { $0.regionCode == 11440 }
    )

    XCTAssertEqual(mapo.address, "서울특별시 마포구")
    XCTAssertEqual(mapo.shortSignupLocation.lat, 0)
    XCTAssertEqual(mapo.shortSignupLocation.lon, 0)
  }

  func testSearchIgnoresAddressWhitespace() {
    let result = CoarseRegionSelectionPolicy.filtered(
      PreviewCoarseRegionCatalog.options,
      query: "성남시분당구"
    )

    XCTAssertEqual(result.map(\.regionCode), [41135])
  }

  func testContinueRequiresAnOptionFromPresentedCatalog() throws {
    let mapo = try XCTUnwrap(PreviewCoarseRegionCatalog.options.first)
    let foreign = try XCTUnwrap(
      CoarseRegionOption(address: "미리보기 외 지역", regionCode: 99999)
    )

    XCTAssertFalse(CoarseRegionSelectionPolicy.canContinue(
      selected: nil,
      options: PreviewCoarseRegionCatalog.options
    ))
    XCTAssertTrue(CoarseRegionSelectionPolicy.canContinue(
      selected: mapo,
      options: PreviewCoarseRegionCatalog.options
    ))
    XCTAssertFalse(CoarseRegionSelectionPolicy.canContinue(
      selected: foreign,
      options: PreviewCoarseRegionCatalog.options
    ))
  }
}
