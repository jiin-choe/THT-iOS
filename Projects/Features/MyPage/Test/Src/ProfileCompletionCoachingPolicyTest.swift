import XCTest
import Domain

@testable import MyPage

final class ProfileCompletionCoachingPolicyTest: XCTestCase {
  func testMissingTrustPhotoDoesNotChangeOptionalProgress() {
    let result = make(hasPhoto: false, introduction: true, interests: false, idealTypes: false)

    XCTAssertEqual(result.statusText, "선택 프로필 1 / 7")
    XCTAssertEqual(result.progress, 1.0 / 7.0, accuracy: 0.0001)
    XCTAssertEqual(result.action, .photo)
  }

  func testEmptyOptionalProfileStartsWithIntroduction() {
    let result = make(hasPhoto: true, introduction: false, interests: false, idealTypes: false)

    XCTAssertEqual(result.statusText, "선택 프로필 0 / 7")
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
    let result = make(
      hasPhoto: true,
      introduction: true,
      interests: true,
      idealTypes: true,
      height: true,
      smoking: true,
      drinking: true,
      religion: true
    )

    XCTAssertEqual(result.statusText, "선택 프로필 7 / 7")
    XCTAssertEqual(result.progress, 1)
    XCTAssertNil(result.action)
    XCTAssertNil(result.actionText)
  }

  func testLifestyleFieldsRemainOptionalAndUseStableServerKeys() {
    let result = make(
      hasPhoto: true,
      introduction: true,
      interests: true,
      idealTypes: true,
      height: true,
      smoking: false,
      drinking: false,
      religion: false
    )

    XCTAssertEqual(result.statusText, "선택 프로필 4 / 7")
    XCTAssertEqual(result.action, .smoking)
    XCTAssertEqual(result.action?.serverFieldKey, "smoking")
    XCTAssertTrue(result.coachingText.contains("선택 사항"))
  }

  func testMissingLifestyleRowsDoNotFabricateProfileValues() {
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .height(nil)).content as? String,
      "키 추가하기"
    )
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .smoking(nil)).content as? String,
      "흡연 정보 추가하기"
    )
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .drinking(nil)).content as? String,
      "음주 정보 추가하기"
    )
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .religion(nil)).content as? String,
      "종교 정보 추가하기"
    )
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .smoking(Frequency.none)).content as? String,
      "안 함"
    )
    XCTAssertEqual(
      MyPageInfoCollectionViewCellViewModel(model: .religion(Religion.none)).content as? String,
      "무교"
    )
  }

  private func make(
    hasPhoto: Bool,
    introduction: Bool,
    interests: Bool,
    idealTypes: Bool,
    height: Bool = false,
    smoking: Bool = false,
    drinking: Bool = false,
    religion: Bool = false
  ) -> ProfileCompletionCoaching {
    ProfileCompletionCoachingPolicy.make(
      from: ProfileCompletionCoachingSnapshot(
        hasTrustPhoto: hasPhoto,
        hasIntroduction: introduction,
        hasInterests: interests,
        hasIdealTypes: idealTypes,
        hasHeight: height,
        hasSmoking: smoking,
        hasDrinking: drinking,
        hasReligion: religion
      )
    )
  }
}
