import XCTest
import Domain
import Networks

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

  func testReauthenticationCopyExplainsExpiryRetentionAndResume() {
    XCTAssertTrue(ShortSignupReauthenticationPolicy.message.contains("인증 시간이 지났"))
    XCTAssertTrue(ShortSignupReauthenticationPolicy.message.contains("최대 7일"))
    XCTAssertTrue(ShortSignupReauthenticationPolicy.message.contains("이어서"))
    XCTAssertEqual(
      ShortSignupReauthenticationPolicy.reauthenticateTitle,
      "휴대폰 다시 인증"
    )
    XCTAssertEqual(ShortSignupReauthenticationPolicy.reviewTitle, "입력 내용 확인")
  }

  func testOnlyStableRemoteCodeMapsToPhoneReauthentication() {
    XCTAssertNotNil(SignUpError(remoteCode: "PHONE_VERIFICATION_REQUIRED"))
    XCTAssertNil(SignUpError(remoteCode: "유효한 휴대폰 인증이 필요합니다."))
    XCTAssertNil(SignUpError(remoteCode: nil))
  }

  func testLegacyErrorEnvelopeStillDecodesWithoutStableCode() throws {
    let response = try JSONDecoder().decode(
      APIError.Response.self,
      from: Data(
        """
        {
          "timestamp":"2026-08-10T00:00:00Z",
          "status":400,
          "error":"Bad Request",
          "path":"/users/join/signup/short",
          "message":"synthetic failure"
        }
        """.utf8
      )
    )

    XCTAssertNil(response.code)
  }

  func testTypedErrorEnvelopeDecodesStableReauthenticationCode() throws {
    let response = try JSONDecoder().decode(
      APIError.Response.self,
      from: Data(
        """
        {
          "timestamp":"2026-08-10T00:00:00Z",
          "status":400,
          "error":"Bad Request",
          "code":"PHONE_VERIFICATION_REQUIRED",
          "path":"/users/join/signup/short",
          "message":"synthetic failure"
        }
        """.utf8
      )
    )

    XCTAssertNotNil(SignUpError(remoteCode: response.code))
  }
}
