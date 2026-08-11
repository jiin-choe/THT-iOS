import XCTest

@testable import MyPage

final class AccountIdentityPresentationPolicyTest: XCTestCase {
  func testPhonePresentationMasksValueAndNeverAllowsMutation() {
    let presentation = AccountIdentityPresentationPolicy.make(
      kind: .phone,
      value: "010-1234-5678"
    )

    XCTAssertEqual(presentation.displayedValue, "010 •••• 5678")
    XCTAssertTrue(presentation.purpose.contains("프로필에는 공개되지 않아요"))
    XCTAssertTrue(presentation.changeBoundary.contains("최근 재인증"))
    XCTAssertTrue(presentation.changeBoundary.contains("소유권 확인"))
    XCTAssertFalse(presentation.mutationAllowed)
  }

  func testEmailPresentationMasksLocalPartAndNeverAllowsMutation() {
    let presentation = AccountIdentityPresentationPolicy.make(
      kind: .email,
      value: "preview@falling.test"
    )

    XCTAssertEqual(presentation.displayedValue, "pr•••@falling.test")
    XCTAssertTrue(presentation.changeBoundary.contains("새 이메일 소유권 확인"))
    XCTAssertFalse(presentation.mutationAllowed)
  }

  func testMissingAndMalformedValuesDoNotFabricateIdentity() {
    XCTAssertEqual(
      AccountIdentityPresentationPolicy.make(kind: .email, value: "").displayedValue,
      "등록되지 않음"
    )
    XCTAssertEqual(
      AccountIdentityPresentationPolicy.make(kind: .phone, value: "unknown").displayedValue,
      "등록됨"
    )
  }

  func testSocialIdentityUsesSeparateReadOnlyRoute() {
    let presentation = AccountIdentityPresentationPolicy.make(kind: .social, value: "Apple")

    XCTAssertEqual(AccountIdentityKind(menuTitle: "연동된 SNS"), .social)
    XCTAssertEqual(presentation.displayedValue, "Apple")
    XCTAssertTrue(presentation.changeBoundary.contains("연결을 바꾸거나 해제할 수 없어요"))
    XCTAssertFalse(presentation.mutationAllowed)
  }

  func testOnlyKnownAccountRowsResolveToIdentityDetails() {
    XCTAssertEqual(AccountIdentityKind(menuTitle: "핸드폰 번호"), .phone)
    XCTAssertEqual(AccountIdentityKind(menuTitle: "이메일"), .email)
    XCTAssertNil(AccountIdentityKind(menuTitle: "계정 설정"))
  }
}
