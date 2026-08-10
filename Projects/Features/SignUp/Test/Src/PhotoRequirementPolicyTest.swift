import XCTest

@testable import SignUp

final class PhotoRequirementPolicyTest: XCTestCase {
  func testShortFlowCanContinueWithOneNonemptyPhoto() {
    XCTAssertTrue(PhotoRequirementPolicy.canContinue(
      images: [Data([1]), nil, nil],
      requiredCount: 1
    ))
  }

  func testLegacyFlowStillRequiresTwoPhotos() {
    XCTAssertFalse(PhotoRequirementPolicy.canContinue(
      images: [Data([1]), nil, nil],
      requiredCount: 2
    ))
    XCTAssertTrue(PhotoRequirementPolicy.canContinue(
      images: [Data([1]), Data([2]), nil],
      requiredCount: 2
    ))
  }

  func testEmptyPhotoDataNeverSatisfiesRequirement() {
    XCTAssertFalse(PhotoRequirementPolicy.canContinue(
      images: [Data(), Data([2]), nil],
      requiredCount: 1
    ))
  }

  func testPhotoGuideCopyAvoidsUnsupportedOutcomeClaims() {
    XCTAssertTrue(PhotoRequirementPolicy.guideCopy.contains("알아볼 수 있도록"))
    XCTAssertFalse(PhotoRequirementPolicy.guideCopy.contains("수락률"))
    XCTAssertFalse(PhotoRequirementPolicy.guideCopy.contains("높아져"))
  }

  func testShortFlowShowsOnlyOnePhotoSlotWhileLegacyKeepsThree() {
    XCTAssertEqual(PhotoRequirementPolicy.visibleSlotCount(requiredCount: 1), 1)
    XCTAssertEqual(PhotoRequirementPolicy.visibleSlotCount(requiredCount: 2), 3)
  }
}
