import Foundation

public struct ShortSignUpReq: Encodable, Equatable {
  public struct Agreement: Encodable, Equatable {
    public let serviceUseAgree: Bool
    public let personalPrivacyInfoAgree: Bool
    public let locationServiceAgree: Bool
    public let marketingAgree: Bool
  }

  public struct Location: Encodable, Equatable {
    public let address: String
    public let regionCode: Int
    public let lat: Double?
    public let lon: Double?
  }

  public let phoneVerificationToken: String
  public let phoneNumber: String
  public let username: String
  public let email: String?
  public let birthDay: String
  public let gender: Gender
  public let preferGender: Gender
  public let agreement: Agreement
  public let agreementEvidence: [SignUpAgreementEvidence]
  public let locationRequest: Location
  public let photoList: [String]?
  public let profilePhotoBootstrapIds: [String]
  public let snsType: SNSType
  public let snsUniqueId: String

  public init?(
    pendingUser: PendingUser,
    phoneVerificationToken: String,
    profilePhotoBootstrapIds: [String]
  ) {
    let phoneVerificationToken = phoneVerificationToken.trimmingCharacters(in: .whitespacesAndNewlines)
    let phoneNumber = pendingUser.phoneNumber.filter(\.isNumber)
    let username = pendingUser.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let birthDay = pendingUser.birthday?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let email = pendingUser.email?.trimmingCharacters(in: .whitespacesAndNewlines)
    let bootstrapIds = profilePhotoBootstrapIds.map {
      $0.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    let agreement = Agreement(
      serviceUseAgree: pendingUser.userAgreements["serviceUseAgree"] == true,
      personalPrivacyInfoAgree: pendingUser.userAgreements["personalPrivacyInfoAgree"] == true,
      locationServiceAgree: pendingUser.userAgreements["locationServiceAgree"] == true,
      marketingAgree: pendingUser.userAgreements["marketingAgree"] == true
    )

    guard
      phoneVerificationToken.isEmpty == false,
      (10...11).contains(phoneNumber.count),
      username.isEmpty == false,
      birthDay.isEmpty == false,
      let gender = pendingUser.gender,
      let preferGender = pendingUser.preferGender,
      let location = pendingUser.address,
      location.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
      location.regionCode > 0,
      agreement.serviceUseAgree,
      agreement.personalPrivacyInfoAgree,
      agreement.locationServiceAgree,
      (1...3).contains(bootstrapIds.count),
      Set(bootstrapIds).count == bootstrapIds.count,
      bootstrapIds.allSatisfy({ $0.isEmpty == false && $0.count <= 64 }),
      let agreementEvidence = pendingUser.agreementEvidence,
      Self.isValidEvidence(agreementEvidence, agreement: agreement)
    else { return nil }

    self.phoneVerificationToken = phoneVerificationToken
    self.phoneNumber = phoneNumber
    self.username = username
    self.email = email?.isEmpty == false ? email : nil
    self.birthDay = birthDay
    self.gender = gender
    self.preferGender = preferGender
    self.agreement = agreement
    self.agreementEvidence = agreementEvidence.sorted { $0.name < $1.name }
    self.locationRequest = Location(
      address: location.address.trimmingCharacters(in: .whitespacesAndNewlines),
      regionCode: location.regionCode,
      lat: nil,
      lon: nil
    )
    photoList = nil
    self.profilePhotoBootstrapIds = bootstrapIds
    snsType = .normal
    snsUniqueId = ""
  }

  private static func isValidEvidence(
    _ evidence: [SignUpAgreementEvidence],
    agreement: Agreement
  ) -> Bool {
    guard
      evidence.count == SignUpAgreementEvidence.supportedNames.count,
      Set(evidence.map(\.name)) == Set(SignUpAgreementEvidence.supportedNames)
    else { return false }

    let values = [
      "serviceUseAgree": agreement.serviceUseAgree,
      "personalPrivacyInfoAgree": agreement.personalPrivacyInfoAgree,
      "locationServiceAgree": agreement.locationServiceAgree,
      "marketingAgree": agreement.marketingAgree
    ]
    return evidence.allSatisfy { item in
      item.decision == (values[item.name] == true ? .accepted : .declined)
    }
  }
}

public struct ShortSignUpResponse: Decodable {
  public struct ProfileCompletion: Decodable {
    public struct NextBestAction: Decodable {
      public let field: String
      public let title: String
      public let required: Bool
    }

    public let score: Int
    public let discoveryEligible: Bool
    public let missingFields: [String]
    public let nextBestActions: [NextBestAction]
  }

  public let accessToken: String
  public let accessTokenExpiresIn: Double
  public let userUuid: String
  public let profileCompletion: ProfileCompletion?

  public var token: Token {
    Token(
      accessToken: accessToken,
      accessTokenExpiresIn: accessTokenExpiresIn,
      userUuid: userUuid
    )
  }
}
