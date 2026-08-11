import XCTest

@testable import MyPage
import Domain
import MyPageInterface

final class AccountWithdrawalSafetyPolicyTest: XCTestCase {
  func testEntryAndFinalConfirmationAreSeparate() {
    XCTAssertEqual(MyPageAlertType.deactivate.topActionTitle, "계속하기")
    XCTAssertEqual(MyPageAlertType.withdrawalRequest.topActionTitle, "탈퇴 요청")
    XCTAssertTrue(AccountWithdrawalSubmissionPolicy.requiresExplicitConfirmation)
  }

  func testCopyDescribesRequestWithoutPromisingCompleteImmediateDeletion() {
    let copy = [
      AccountWithdrawalCopy.overviewDescription,
      AccountWithdrawalCopy.finalConfirmationMessage,
      AccountWithdrawalCopy.completionDescription
    ].joined(separator: " ")

    XCTAssertTrue(copy.contains("데이터 삭제 범위와 일정"))
    XCTAssertFalse(copy.contains("모든 정보"))
    XCTAssertFalse(copy.contains("복구 불가"))
    XCTAssertFalse(copy.contains("gmail.com"))
  }

  func testSubmissionRequiresAReasonOrUserFeedback() {
    XCTAssertEqual(
      AccountWithdrawalSubmissionPolicy.make(selectedReason: nil, feedback: ""),
      .failure(.missingReasonOrFeedback)
    )
  }

  func testUserFeedbackCanUseTheExistingOtherReasonContract() {
    XCTAssertEqual(
      AccountWithdrawalSubmissionPolicy.make(selectedReason: nil, feedback: "잠시 쉬고 싶어요"),
      .success(AccountWithdrawalSubmission(reason: "기타", feedback: "잠시 쉬고 싶어요"))
    )
  }

  func testSubmissionMatchesServerLengthLimits() {
    XCTAssertEqual(
      AccountWithdrawalSubmissionPolicy.make(
        selectedReason: String(repeating: "가", count: 101),
        feedback: ""
      ),
      .failure(.reasonTooLong)
    )
    XCTAssertEqual(
      AccountWithdrawalSubmissionPolicy.make(
        selectedReason: "기타",
        feedback: String(repeating: "가", count: 501)
      ),
      .failure(.feedbackTooLong)
    )
  }

  func testSubmissionIsNotDeliveredUntilExplicitConfirmationRuns() {
    let submission = AccountWithdrawalSubmission(reason: "기타", feedback: "잠시 쉬고 싶어요")
    var delivered: [AccountWithdrawalSubmission] = []

    let confirmation = AccountWithdrawalConfirmationGate.makeConfirmation(
      submission: submission,
      onConfirmed: { delivered.append($0) }
    )

    XCTAssertTrue(delivered.isEmpty)
    confirmation()
    XCTAssertEqual(delivered, [submission])
  }

  func testTransportUsesTheExactLegacyServerFeedbackKey() throws {
    let request = AccountWithdrawalRequest(reason: "기타", feedback: "잠시 쉬고 싶어요")
    let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(request))
    let json = try XCTUnwrap(object as? [String: String])

    XCTAssertEqual(json["reason"], "기타")
    XCTAssertEqual(json["feedBack"], "잠시 쉬고 싶어요")
    XCTAssertNil(json["feedback"])
  }
}
