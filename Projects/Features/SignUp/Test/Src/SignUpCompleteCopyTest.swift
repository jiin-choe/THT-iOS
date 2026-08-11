import XCTest

@testable import SignUp

final class SignUpCompleteCopyTest: XCTestCase {
  func testCompletionSeparatesRequiredSignupFromOptionalProfile() {
    XCTAssertTrue(SignUpCompleteCopy.title.contains("가입이 완료"))
    XCTAssertTrue(SignUpCompleteCopy.description.contains("필수 가입은 끝났어요"))
    XCTAssertTrue(SignUpCompleteCopy.description.contains("나중에 설정"))
    XCTAssertTrue(SignUpCompleteCopy.optionalDisclosure.contains("선택 사항"))
    XCTAssertTrue(SignUpCompleteCopy.optionalDisclosure.contains("건너뛰어도"))
  }

  func testOptionalBenefitCopyDoesNotPromiseAResult() {
    XCTAssertTrue(SignUpCompleteCopy.optionalDescription.contains("도움이 될 수 있어요"))
    XCTAssertFalse(SignUpCompleteCopy.optionalDescription.contains("매칭률"))
    XCTAssertFalse(SignUpCompleteCopy.optionalDescription.contains("보장"))
  }

  func testPrimaryActionNamesTheDailyTopicDestination() {
    XCTAssertTrue(SignUpCompleteCopy.title.contains("오늘의 주제"))
    XCTAssertEqual(SignUpCompleteCopy.primaryAction, "오늘의 주제 선택하기")
  }
}
