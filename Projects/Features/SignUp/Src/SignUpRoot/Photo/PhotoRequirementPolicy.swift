import Foundation

enum PhotoRequirementPolicy {
  static let guideCopy = "상대가 회원님을 알아볼 수 있도록 얼굴이 잘 보이는 사진을 선택해주세요."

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
