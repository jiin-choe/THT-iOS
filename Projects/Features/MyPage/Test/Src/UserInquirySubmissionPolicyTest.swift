import XCTest

@testable import MyPage

final class UserInquirySubmissionPolicyTest: XCTestCase {
  func testContentOnlyInquiryDoesNotFabricateEmailConsent() throws {
    let submission = try UserInquirySubmissionPolicy.make(
      emailReplyEnabled: false,
      email: "ignored@example.test",
      content: "  앱 이용 중 오류가 발생했어요.  "
    ).get()

    XCTAssertNil(submission.email)
    XCTAssertEqual(submission.content, "앱 이용 중 오류가 발생했어요.")
    XCTAssertFalse(submission.isEmailReplyEnabled)
  }

  func testEmailReplyRequiresValidAddress() {
    XCTAssertEqual(
      UserInquirySubmissionPolicy.make(
        emailReplyEnabled: true,
        email: "not-an-email",
        content: "문의"
      ),
      .failure(.invalidEmail)
    )
  }

  func testEmailReplyPreservesExplicitConsentOnly() throws {
    let submission = try UserInquirySubmissionPolicy.make(
      emailReplyEnabled: true,
      email: "  preview@example.test  ",
      content: "문의"
    ).get()

    XCTAssertEqual(submission.email, "preview@example.test")
    XCTAssertTrue(submission.isEmailReplyEnabled)
  }

  func testEmptyContentIsRejected() {
    XCTAssertEqual(
      UserInquirySubmissionPolicy.make(
        emailReplyEnabled: false,
        email: "",
        content: " \n "
      ),
      .failure(.emptyContent)
    )
  }

  func testContentOverServerLimitIsRejected() {
    XCTAssertEqual(
      UserInquirySubmissionPolicy.make(
        emailReplyEnabled: false,
        email: "",
        content: String(repeating: "가", count: 2_001)
      ),
      .failure(.contentTooLong)
    )
  }
}
