import XCTest

@testable import MyPage

final class LocationSettingsSafetyPolicyTest: XCTestCase {
  func testPreciseLocationReadAndMutationAreDisabled() {
    let presentation = LocationSettingsSafetyPolicy.make(
      address: "서울특별시 강남구 역삼동 123"
    )

    XCTAssertFalse(presentation.preciseLocationReadAllowed)
    XCTAssertFalse(presentation.mutationAllowed)
  }

  func testAddressIsReducedToCoarseRegion() {
    XCTAssertEqual(
      LocationSettingsSafetyPolicy.make(
        address: "서울특별시 강남구 역삼동 123"
      ).displayedRegion,
      "서울특별시 강남구"
    )
  }

  func testMissingAddressDoesNotFabricateRegion() {
    XCTAssertEqual(
      LocationSettingsSafetyPolicy.make(address: nil).displayedRegion,
      "설정된 지역 없음"
    )
  }

  func testBoundaryCopyDisclosesNoPreciseLocationTransport() {
    let boundary = LocationSettingsSafetyPolicy.make(address: nil).boundaryText

    XCTAssertTrue(boundary.contains("현재 위치를 읽거나 정밀 좌표를 서버로 보내지 않아요"))
  }
}
