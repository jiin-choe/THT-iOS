import XCTest

@testable import SignUp

final class ShortSignUpProgressStepTest: XCTestCase {
  func testRequiredShortFlowHasSixOrderedSteps() {
    XCTAssertEqual(
      ShortSignUpProgressStep.allCases,
      [.policy, .nickname, .identity, .preference, .photo, .region]
    )
  }

  func testProgressAdvancesMonotonicallyAndCompletesAtRegion() {
    let progress = ShortSignUpProgressStep.allCases.map(\.progress)

    XCTAssertEqual(progress[0], 1.0 / 6.0, accuracy: 0.0001)
    XCTAssertTrue(
      zip(progress, progress.dropFirst()).allSatisfy { pair in
        pair.0 < pair.1
      }
    )
    XCTAssertEqual(progress[5], 1, accuracy: 0.0001)
  }
}
