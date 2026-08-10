import XCTest

@testable import MyPage

final class ProfileCompletionCoachingPolicyTest: XCTestCase {
  func testMissingTrustPhotoDoesNotChangeOptionalProgress() {
    let result = make(hasPhoto: false, introduction: true, interests: false, idealTypes: false)

    XCTAssertEqual(result.statusText, "선택 프로필 1 / 3")
    XCTAssertEqual(result.progress, 1.0 / 3.0, accuracy: 0.0001)
    XCTAssertEqual(result.action, .photo)
  }

  func testEmptyOptionalProfileStartsWithIntroduction() {
    let result = make(hasPhoto: true, introduction: false, interests: false, idealTypes: false)

    XCTAssertEqual(result.statusText, "선택 프로필 0 / 3")
    XCTAssertEqual(result.action, .introduction)
    XCTAssertTrue(result.coachingText.contains("도움이 될 수 있어요"))
  }

  func testCoachingAdvancesThroughObservableOptionalFields() {
    XCTAssertEqual(
      make(hasPhoto: true, introduction: true, interests: false, idealTypes: false).action,
      .interests
    )
    XCTAssertEqual(
      make(hasPhoto: true, introduction: true, interests: true, idealTypes: false).action,
      .idealTypes
    )
  }

  func testCompletedOptionalProfileHasNoForcedAction() {
    let result = make(hasPhoto: true, introduction: true, interests: true, idealTypes: true)

    XCTAssertEqual(result.statusText, "선택 프로필 3 / 3")
    XCTAssertEqual(result.progress, 1)
    XCTAssertNil(result.action)
    XCTAssertNil(result.actionText)
  }

  private func make(
    hasPhoto: Bool,
    introduction: Bool,
    interests: Bool,
    idealTypes: Bool
  ) -> ProfileCompletionCoaching {
    ProfileCompletionCoachingPolicy.make(
      from: ProfileCompletionCoachingSnapshot(
        hasTrustPhoto: hasPhoto,
        hasIntroduction: introduction,
        hasInterests: interests,
        hasIdealTypes: idealTypes
      )
    )
  }
}
