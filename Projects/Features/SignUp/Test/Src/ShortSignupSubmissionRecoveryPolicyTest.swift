import XCTest

@testable import SignUp

final class ShortSignupSubmissionRecoveryPolicyTest: XCTestCase {
  func testSubmissionCanStartOnlyWhenNoRequestIsInFlight() {
    XCTAssertTrue(
      ShortSignupSubmissionRecoveryPolicy.canStartSubmission(isInFlight: false)
    )
    XCTAssertFalse(
      ShortSignupSubmissionRecoveryPolicy.canStartSubmission(isInFlight: true)
    )
  }

  func testRecoveryCopyPreservesInputAndOffersExplicitActions() {
    XCTAssertTrue(ShortSignupSubmissionRecoveryPolicy.message.contains("입력은 그대로 유지"))
    XCTAssertEqual(ShortSignupSubmissionRecoveryPolicy.retryTitle, "다시 시도")
    XCTAssertEqual(ShortSignupSubmissionRecoveryPolicy.reviewTitle, "선택 내용 확인")
  }

  func testRecoveryCopyAvoidsOutcomeClaimsAndBackendDetails() {
    let copy = [
      ShortSignupSubmissionRecoveryPolicy.title,
      ShortSignupSubmissionRecoveryPolicy.message
    ].joined(separator: " ")

    XCTAssertFalse(copy.contains("매칭률"))
    XCTAssertFalse(copy.contains("보장"))
    XCTAssertFalse(copy.localizedCaseInsensitiveContains("exception"))
    XCTAssertFalse(copy.contains("http"))
  }

  func testPhotoPreparationCanStartOnlyWhenNoRequestIsInFlight() {
    XCTAssertTrue(ShortSignupPhotoRecoveryPolicy.canStartPreparation(isInFlight: false))
    XCTAssertFalse(ShortSignupPhotoRecoveryPolicy.canStartPreparation(isInFlight: true))
  }

  func testPhotoRecoveryPreservesSelectionAndOffersExplicitActions() {
    XCTAssertTrue(ShortSignupPhotoRecoveryPolicy.message.contains("선택한 사진은 그대로 유지"))
    XCTAssertEqual(ShortSignupPhotoRecoveryPolicy.retryTitle, "다시 시도")
    XCTAssertEqual(ShortSignupPhotoRecoveryPolicy.reviewTitle, "다른 사진 선택")
  }
}
