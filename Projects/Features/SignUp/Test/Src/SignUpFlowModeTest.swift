import XCTest
import Domain

@testable import SignUp

final class SignUpFlowModeTest: XCTestCase {
  func testShortFlowRequiresBothExplicitPreviewFlagAndPhoneProof() {
    XCTAssertEqual(
      SignUpFlowMode.resolve(
        phoneVerificationToken: "proof",
        syntheticShortPreviewEnabled: false
      ),
      .legacy
    )
    XCTAssertEqual(
      SignUpFlowMode.resolve(
        phoneVerificationToken: nil,
        syntheticShortPreviewEnabled: true
      ),
      .legacy
    )
  }

  func testShortFlowTrimsPhoneProofWithoutPersistingIt() {
    XCTAssertEqual(
      SignUpFlowMode.resolve(
        phoneVerificationToken: "  synthetic-proof  ",
        syntheticShortPreviewEnabled: true
      ),
      .syntheticShort(phoneVerificationToken: "synthetic-proof")
    )
  }

  func testResumeRequiresCompleteAgreementEvidenceMatchingSelections() throws {
    var user = PendingUser(
      phoneNumber: "01000000000",
      userAgreements: [
        "serviceUseAgree": true,
        "personalPrivacyInfoAgree": true,
        "locationServiceAgree": true,
        "marketingAgree": false
      ],
      agreementEvidence: makeEvidence(marketingDecision: .declined)
    )

    XCTAssertTrue(ShortSignupProgressPolicy.hasCompleteAgreementEvidence(user))

    user.userAgreements["locationServiceAgree"] = false
    XCTAssertFalse(ShortSignupProgressPolicy.hasCompleteAgreementEvidence(user))

    user.userAgreements["locationServiceAgree"] = true
    user.agreementEvidence = makeEvidence(marketingDecision: .accepted)
    XCTAssertFalse(ShortSignupProgressPolicy.hasCompleteAgreementEvidence(user))
  }

  func testIdentityDisclosureExplainsPurposePrivacyAndCorrectionBoundary() {
    let message = SignupIdentityDisclosureCopy.message

    XCTAssertTrue(message.contains("성인 여부"))
    XCTAssertTrue(message.contains("추천 기준"))
    XCTAssertTrue(message.contains("생년월일은 프로필에 공개되지 않아요"))
    XCTAssertTrue(message.contains("앱에서 직접 변경할 수 없"))
    XCTAssertTrue(message.contains("고객센터"))
    XCTAssertFalse(message.contains("마이페이지에서 변경"))
  }

  func testPreferenceDisclosureExplainsPurposePrivacyAndLaterEditing() {
    let message = SignupPreferenceDisclosureCopy.message

    XCTAssertTrue(message.contains("추천 상대 범위"))
    XCTAssertTrue(message.contains("프로필에는 표시되지 않"))
    XCTAssertTrue(message.contains("나중에 설정에서 변경"))
    XCTAssertFalse(message.contains("매칭률"))
    XCTAssertFalse(message.contains("소울메이트"))
  }

  private func makeEvidence(
    marketingDecision: SignUpAgreementEvidence.Decision
  ) -> [SignUpAgreementEvidence] {
    SignUpAgreementEvidence.supportedNames.compactMap { name in
      SignUpAgreementEvidence(
        name: name,
        documentVersion: "preview-2026-08-05.1",
        locale: "ko-KR",
        decision: name == "marketingAgree" ? marketingDecision : .accepted
      )
    }
  }
}
