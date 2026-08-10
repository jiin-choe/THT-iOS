import Foundation

public struct PhoneAuthChallenge: Decodable, Equatable {
  public let challengeId: String
  public let expiresInSeconds: Int
  public let resendAfterSeconds: Int

  public init(challengeId: String, expiresInSeconds: Int, resendAfterSeconds: Int) {
    self.challengeId = challengeId
    self.expiresInSeconds = expiresInSeconds
    self.resendAfterSeconds = resendAfterSeconds
  }
}

public struct PhoneAuthVerificationResult: Decodable, Equatable {
  public let verified: Bool
  public let verificationToken: String?

  public init(verified: Bool, verificationToken: String?) {
    self.verified = verified
    self.verificationToken = verificationToken
  }
}

public struct VerifiedPhoneNumber: Equatable {
  public let phoneNumber: String
  public let verificationToken: String

  public init?(phoneNumber: String, verificationToken: String) {
    let phoneNumber = phoneNumber.filter(\.isNumber)
    let verificationToken = verificationToken.trimmingCharacters(in: .whitespacesAndNewlines)
    guard
      phoneNumber.range(of: "^01[016789][0-9]{8}$", options: .regularExpression) != nil,
      verificationToken.isEmpty == false
    else { return nil }

    self.phoneNumber = phoneNumber
    self.verificationToken = verificationToken
  }
}

public struct UserAccountStatus: Decodable, Equatable {
  public let isSignUp: Bool

  public init(isSignUp: Bool) {
    self.isSignUp = isSignUp
  }
}
