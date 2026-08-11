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

  func testServerMissingFieldsCanClearStaleLocalPresence() {
    let completion = ProfileCompletionStatus(
      score: 71,
      discoveryEligible: true,
      missingFields: ["height", "religion"],
      nextBestActions: []
    )

    let result = ProfileCompletionPresencePolicy.applying(
      completion,
      to: presence(all: true)
    )

    XCTAssertFalse(result.hasHeight)
    XCTAssertFalse(result.hasReligion)
    XCTAssertTrue(result.hasSmoking)
    XCTAssertTrue(result.hasDrinking)
  }

  func testServerCompletionNeverFabricatesAbsentLocalValues() {
    let completion = ProfileCompletionStatus(
      score: 100,
      discoveryEligible: true,
      missingFields: [],
      nextBestActions: []
    )

    let result = ProfileCompletionPresencePolicy.applying(
      completion,
      to: presence(all: false)
    )

    XCTAssertFalse(result.hasIntroduction)
    XCTAssertFalse(result.hasInterests)
    XCTAssertFalse(result.hasIdealTypes)
    XCTAssertFalse(result.hasHeight)
    XCTAssertFalse(result.hasSmoking)
    XCTAssertFalse(result.hasDrinking)
    XCTAssertFalse(result.hasReligion)
  }

  func testUnknownServerFieldDoesNotChangeKnownPresence() {
    let completion = ProfileCompletionStatus(
      score: 86,
      discoveryEligible: true,
      missingFields: ["futureOptionalField"],
      nextBestActions: []
    )

    XCTAssertEqual(
      ProfileCompletionPresencePolicy.applying(completion, to: presence(all: true)),
      presence(all: true)
    )
  }

  func testOptionalTagCanBeSavedWithOneSelection() {
    XCTAssertTrue(OptionalProfileSelectionPolicy.canSave(initial: [1, 2], current: [3]))
  }

  func testOptionalTagCanBeSavedWithTwoOrThreeSelections() {
    XCTAssertTrue(OptionalProfileSelectionPolicy.canSave(initial: [1], current: [1, 2]))
    XCTAssertTrue(OptionalProfileSelectionPolicy.canSave(initial: [1], current: [1, 2, 3]))
  }

  func testOptionalTagCannotUseSaveButtonForFullDeletion() {
    XCTAssertFalse(OptionalProfileSelectionPolicy.canSave(initial: [1], current: []))
  }

  func testOptionalTagCannotSaveUnchangedOrMoreThanThreeSelections() {
    XCTAssertFalse(OptionalProfileSelectionPolicy.canSave(initial: [1, 2], current: [2, 1]))
    XCTAssertFalse(OptionalProfileSelectionPolicy.canSave(initial: [1], current: [1, 2, 3, 4]))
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

  private func presence(all value: Bool) -> OptionalProfilePresence {
    OptionalProfilePresence(
      hasIntroduction: value,
      hasHeight: value,
      hasSmoking: value,
      hasDrinking: value,
      hasReligion: value,
      hasIdealTypes: value,
      hasInterests: value
    )
  }
}
