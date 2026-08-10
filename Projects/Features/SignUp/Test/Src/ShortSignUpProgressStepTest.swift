import XCTest

@testable import SignUp

final class ShortSignUpProgressStepTest: XCTestCase {
  func testRequiredShortFlowHasFiveOrderedProfileSteps() {
    XCTAssertEqual(
      ShortSignUpProgressStep.allCases,
      [.nickname, .identity, .preference, .photo, .region]
    )
  }

  func testProgressAdvancesMonotonicallyAndCompletesAtRegion() {
    let progress = ShortSignUpProgressStep.allCases.map(\.progress)

    XCTAssertEqual(progress[0], 1.0 / 5.0, accuracy: 0.0001)
    XCTAssertTrue(
      zip(progress, progress.dropFirst()).allSatisfy { pair in
        pair.0 < pair.1
      }
    )
    XCTAssertEqual(progress[4], 1, accuracy: 0.0001)
  }

  func testRequiredProgressLabelMatchesRouteOwnedCount() {
    XCTAssertEqual(ShortSignUpProgressStep.nickname.label, "필수 가입 1 / 5")
    XCTAssertEqual(ShortSignUpProgressStep.region.label, "필수 가입 5 / 5")
  }
}
