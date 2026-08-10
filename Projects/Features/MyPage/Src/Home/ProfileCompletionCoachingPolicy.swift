import Foundation

enum ProfileCoachingAction: Equatable {
  case photo
  case introduction
  case interests
  case idealTypes
}

struct ProfileCompletionCoachingSnapshot: Equatable {
  let hasTrustPhoto: Bool
  let hasIntroduction: Bool
  let hasInterests: Bool
  let hasIdealTypes: Bool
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
      snapshot.hasIdealTypes
    ].filter { $0 }.count

    let statusText = "선택 프로필 \(completedOptionalCount) / 3"
    let progress = Double(completedOptionalCount) / 3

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
    return ProfileCompletionCoaching(
      statusText: statusText,
      coachingText: "선택 프로필을 모두 작성했어요. 언제든 다시 수정할 수 있어요.",
      actionText: nil,
      action: nil,
      progress: progress
    )
  }
}
