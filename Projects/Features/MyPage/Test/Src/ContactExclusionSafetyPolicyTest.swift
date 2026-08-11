import XCTest

@testable import MyPage

final class ContactExclusionSafetyPolicyTest: XCTestCase {
  func testSettingsNeverAllowContactReadOrUpload() {
    for status in [
      ContactExclusionStatus.loading,
      .loaded(12),
      .unavailable
    ] {
      let presentation = ContactExclusionSafetyPolicy.make(status: status)
      XCTAssertFalse(presentation.contactReadAllowed)
      XCTAssertFalse(presentation.uploadAllowed)
    }
  }

  func testLoadedStatusUsesOnlyServerOwnedCount() {
    XCTAssertEqual(
      ContactExclusionSafetyPolicy.make(status: .loaded(12)).statusText,
      "기존 제외 설정 12명"
    )
  }

  func testNegativeCountFailsToNeutralZero() {
    XCTAssertEqual(
      ContactExclusionSafetyPolicy.make(status: .loaded(-1)).statusText,
      "기존 제외 설정 0명"
    )
  }

  func testCopyDoesNotClaimUnprovenEncryption() {
    let footer = ContactExclusionSafetyPolicy.make(status: .unavailable).footerText

    XCTAssertTrue(footer.contains("기기 연락처를 읽거나 서버로 보내지 않아요"))
    XCTAssertFalse(footer.contains("암호화"))
    XCTAssertFalse(footer.contains("보호됩니다"))
  }
}
