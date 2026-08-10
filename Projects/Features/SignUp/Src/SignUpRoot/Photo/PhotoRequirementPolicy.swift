import Foundation

enum PhotoRequirementPolicy {
  static func normalizedCount(_ count: Int) -> Int {
    min(max(count, 1), 3)
  }

  static func canContinue(images: [Data?], requiredCount: Int) -> Bool {
    let requiredCount = normalizedCount(requiredCount)
    guard images.count >= requiredCount else { return false }
    return images.prefix(requiredCount).allSatisfy { data in
      data?.isEmpty == false
    }
  }
}
