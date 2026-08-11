import Foundation

public struct AccountWithdrawalRequest: Encodable, Equatable {
  public let reason: String
  public let feedback: String

  public init(reason: String, feedback: String) {
    self.reason = reason
    self.feedback = feedback
  }

  private enum CodingKeys: String, CodingKey {
    case reason
    case feedback = "feedBack"
  }
}
