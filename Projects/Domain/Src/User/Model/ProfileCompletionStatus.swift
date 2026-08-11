import Foundation

public enum OptionalProfileField: String, CaseIterable, Codable {
  case interests
  case idealTypes
  case introduction
  case height
  case smoking
  case drinking
  case religion
}

public struct ProfileCompletionStatus: Decodable, Equatable {
  public struct NextBestAction: Decodable, Equatable {
    public let field: String
    public let title: String
    public let required: Bool

    public init(field: String, title: String, required: Bool) {
      self.field = field
      self.title = title
      self.required = required
    }
  }

  public let score: Int
  public let discoveryEligible: Bool
  public let missingFields: [String]
  public let nextBestActions: [NextBestAction]

  public init(
    score: Int,
    discoveryEligible: Bool,
    missingFields: [String],
    nextBestActions: [NextBestAction]
  ) {
    self.score = score
    self.discoveryEligible = discoveryEligible
    self.missingFields = missingFields
    self.nextBestActions = nextBestActions
  }

  public func isMissing(_ field: OptionalProfileField) -> Bool {
    missingFields.contains(field.rawValue)
  }
}
