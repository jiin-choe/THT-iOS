import Foundation

enum PhotoRequirementPolicy {
  static let guideCopy = "상대가 회원님을 알아볼 수 있도록 얼굴이 잘 보이는 사진을 선택해주세요."

  static func disclosureCopy(requiredCount: Int) -> String {
    if normalizedCount(requiredCount) == 1 {
      return "가입에는 대표 사진 1장만 필요해요.\n다른 회원에게 프로필 사진으로 공개되며, 나중에 프로필에서 변경하거나 더 추가할 수 있어요."
    }
    return "가입에는 대표 사진 2장이 필요해요.\n다른 회원에게 프로필 사진으로 공개되며, 나중에 프로필에서 변경할 수 있어요."
  }

  static func normalizedCount(_ count: Int) -> Int {
    min(max(count, 1), 3)
  }

  static func visibleSlotCount(requiredCount: Int) -> Int {
    normalizedCount(requiredCount) == 1 ? 1 : 3
  }

  static func canContinue(images: [Data?], requiredCount: Int) -> Bool {
    let requiredCount = normalizedCount(requiredCount)
    guard images.count >= requiredCount else { return false }
    return images.prefix(requiredCount).allSatisfy { data in
      data?.isEmpty == false
    }
  }
}
