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
}
