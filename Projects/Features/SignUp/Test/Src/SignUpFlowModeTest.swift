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
