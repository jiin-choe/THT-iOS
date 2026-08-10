import Domain
import Foundation

enum CoarseRegionSelectionPolicy {
  static func filtered(
    _ options: [CoarseRegionOption],
    query: String
  ) -> [CoarseRegionOption] {
    let normalized = query
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .replacingOccurrences(of: " ", with: "")
      .lowercased()
    guard normalized.isEmpty == false else { return options }
    return options.filter {
      $0.address.replacingOccurrences(of: " ", with: "").lowercased().contains(normalized)
    }
  }

  static func canContinue(
    selected: CoarseRegionOption?,
    options: [CoarseRegionOption]
  ) -> Bool {
    guard let selected else { return false }
    return options.contains(selected)
  }
}
