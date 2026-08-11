import Foundation
import Domain

enum ProfileCoachingAction: Equatable {
  case photo
  case introduction
  case interests
  case idealTypes
  case height
  case smoking
  case drinking
  case religion

  var serverFieldKey: String? {
    switch self {
    case .photo: return nil
    case .introduction: return "introduction"
    case .interests: return "interests"
    case .idealTypes: return "idealTypes"
    case .height: return "height"
    case .smoking: return "smoking"
    case .drinking: return "drinking"
    case .religion: return "religion"
    }
  }
}

struct ProfileCompletionCoachingSnapshot: Equatable {
  let hasTrustPhoto: Bool
  let hasIntroduction: Bool
  let hasInterests: Bool
  let hasIdealTypes: Bool
  let hasHeight: Bool
  let hasSmoking: Bool
  let hasDrinking: Bool
  let hasReligion: Bool
}

struct ProfileCompletionCoaching: Equatable {
  let statusText: String
  let coachingText: String
  let actionText: String?
  let action: ProfileCoachingAction?
  let progress: Double
}

enum ProfileCompletionCoachingPolicy {
  static func make(from snapshot: ProfileCompletionCoachingSnapshot) -> ProfileCompletionCoaching {
    let completedOptionalCount = [
      snapshot.hasIntroduction,
      snapshot.hasInterests,
      snapshot.hasIdealTypes,
      snapshot.hasHeight,
      snapshot.hasSmoking,
      snapshot.hasDrinking,
      snapshot.hasReligion
    ].filter { $0 }.count

    let statusText = "선택 프로필 \(completedOptionalCount) / 7"
    let progress = Double(completedOptionalCount) / 7

    guard snapshot.hasTrustPhoto else {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "대표 사진 1장은 안전한 추천을 시작하기 위한 기본 정보예요.",
        actionText: "대표 사진 추가",
        action: .photo,
        progress: progress
      )
    }

    if !snapshot.hasIntroduction {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "소개를 추가하면 첫 대화를 시작하는 데 도움이 될 수 있어요.",
        actionText: "소개 추가",
        action: .introduction,
        progress: progress
      )
    }
    if !snapshot.hasInterests {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "관심사를 추가하면 공통점을 보여주는 데 도움이 될 수 있어요.",
        actionText: "관심사 추가",
        action: .interests,
        progress: progress
      )
    }
    if !snapshot.hasIdealTypes {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "선호 정보를 추가하면 추천 참고 정보를 더 자세히 설정할 수 있어요.",
        actionText: "선호 정보 추가",
        action: .idealTypes,
        progress: progress
      )
    }
    if !snapshot.hasHeight {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "키 정보는 선택 사항이며, 작성한 값은 프로필에 표시돼요.",
        actionText: "키 추가",
        action: .height,
        progress: progress
      )
    }
    if !snapshot.hasSmoking {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "흡연 정보는 선택 사항이며, 작성한 값은 프로필에 표시돼요.",
        actionText: "흡연 정보 추가",
        action: .smoking,
        progress: progress
      )
    }
    if !snapshot.hasDrinking {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "음주 정보는 선택 사항이며, 작성한 값은 프로필에 표시돼요.",
        actionText: "음주 정보 추가",
        action: .drinking,
        progress: progress
      )
    }
    if !snapshot.hasReligion {
      return ProfileCompletionCoaching(
        statusText: statusText,
        coachingText: "종교 정보는 선택 사항이며, 작성한 값은 프로필에 표시돼요.",
        actionText: "종교 정보 추가",
        action: .religion,
        progress: progress
      )
    }
    return ProfileCompletionCoaching(
      statusText: statusText,
      coachingText: "선택 프로필을 모두 작성했어요. 언제든 다시 수정할 수 있어요.",
      actionText: nil,
      action: nil,
      progress: progress
    )
  }
}

enum ProfileCompletionPresencePolicy {
  static func applying(
    _ completion: ProfileCompletionStatus?,
    to presence: OptionalProfilePresence
  ) -> OptionalProfilePresence {
    guard let completion else { return presence }
    var updated = presence

    if completion.isMissing(.introduction) {
      updated.hasIntroduction = false
    }
    if completion.isMissing(.interests) {
      updated.hasInterests = false
    }
    if completion.isMissing(.idealTypes) {
      updated.hasIdealTypes = false
    }
    if completion.isMissing(.height) {
      updated.hasHeight = false
    }
    if completion.isMissing(.smoking) {
      updated.hasSmoking = false
    }
    if completion.isMissing(.drinking) {
      updated.hasDrinking = false
    }
    if completion.isMissing(.religion) {
      updated.hasReligion = false
    }
    return updated
  }
}
