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

  func testPhotoDisclosureExplainsRequirementVisibilityAndLaterEditing() {
    let shortCopy = PhotoRequirementPolicy.disclosureCopy(requiredCount: 1)
    let legacyCopy = PhotoRequirementPolicy.disclosureCopy(requiredCount: 2)

    XCTAssertTrue(shortCopy.contains("대표 사진 1장"))
    XCTAssertTrue(shortCopy.contains("다른 회원"))
    XCTAssertTrue(shortCopy.contains("공개"))
    XCTAssertTrue(shortCopy.contains("변경"))
    XCTAssertTrue(shortCopy.contains("추가"))
    XCTAssertTrue(legacyCopy.contains("대표 사진 2장"))
    XCTAssertTrue(legacyCopy.contains("다른 회원"))
    XCTAssertTrue(legacyCopy.contains("공개"))
    XCTAssertTrue(legacyCopy.contains("변경"))
  }

  func testPhotoDisclosureAvoidsUnsupportedModerationAndMatchClaims() {
    [1, 2].forEach { requiredCount in
      let copy = PhotoRequirementPolicy.disclosureCopy(requiredCount: requiredCount)
      XCTAssertFalse(copy.contains("심사"))
      XCTAssertFalse(copy.contains("매칭률"))
      XCTAssertFalse(copy.contains("소울메이트"))
    }
  }

  func testShortFlowShowsOnlyOnePhotoSlotWhileLegacyKeepsThree() {
    XCTAssertEqual(PhotoRequirementPolicy.visibleSlotCount(requiredCount: 1), 1)
    XCTAssertEqual(PhotoRequirementPolicy.visibleSlotCount(requiredCount: 2), 3)
  }
}
