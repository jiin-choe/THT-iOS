import Foundation

public struct MarketingConsentDocument: Equatable {
  public static let agreementName = "marketingAgree"

  public let title: String
  public let description: String?
  public let detailURL: URL
  public let documentVersion: String
  public let locale: String
  public let effectiveAt: String?

  public init?(_ agreement: AgreementElement) {
    let version = agreement.documentVersion?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let locale = agreement.locale?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

    guard
      agreement.name == Self.agreementName,
      agreement.isRequired == false,
      version.isEmpty == false,
      version.count <= 64,
      locale.isEmpty == false,
      locale.count <= 16,
      let detailURL = LegalDocumentURLPolicy.validatedURL(from: agreement.detailLink)
    else { return nil }

    title = agreement.subject
    description = agreement.description
    self.detailURL = detailURL
    documentVersion = version
    self.locale = locale
    effectiveAt = agreement.effectiveAt
  }
}

public struct MarketingConsentSetting: Equatable {
  public let isAgreed: Bool
  public let document: MarketingConsentDocument

  public init(isAgreed: Bool, document: MarketingConsentDocument) {
    self.isAgreed = isAgreed
    self.document = document
  }
}

public struct MarketingConsentUpdate: Equatable {
  public let isAgreed: Bool
  public let documentVersion: String
  public let locale: String
  public let mutationID: String

  public init(
    isAgreed: Bool,
    documentVersion: String,
    locale: String,
    mutationID: String
  ) {
    self.isAgreed = isAgreed
    self.documentVersion = documentVersion
    self.locale = locale
    self.mutationID = mutationID
  }
}

public enum MarketingConsentError: Error, Equatable {
  case documentUnavailable
}

public enum LegalDocumentURLPolicy {
  public static func validatedURL(from rawValue: String?) -> URL? {
    guard
      let rawValue,
      let components = URLComponents(string: rawValue),
      components.scheme?.lowercased() == "https",
      components.host?.isEmpty == false,
      components.user == nil,
      components.password == nil,
      let url = components.url
    else { return nil }

    return url
  }
}
