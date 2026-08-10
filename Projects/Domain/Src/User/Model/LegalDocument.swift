import Foundation

public enum LegalDocumentKind: CaseIterable, Equatable {
  case serviceTerms
  case privacyPolicy
  case locationTerms

  public var agreementName: String {
    switch self {
    case .serviceTerms: return "serviceUseAgree"
    case .privacyPolicy: return "personalPrivacyInfoAgree"
    case .locationTerms: return "locationServiceAgree"
    }
  }

  public var displayTitle: String {
    switch self {
    case .serviceTerms: return "서비스 이용약관"
    case .privacyPolicy: return "개인정보 처리방침"
    case .locationTerms: return "위치정보 이용약관"
    }
  }

  public init?(displayTitle: String) {
    guard let kind = Self.allCases.first(where: { $0.displayTitle == displayTitle }) else {
      return nil
    }
    self = kind
  }
}

public struct LegalDocument: Equatable {
  public let kind: LegalDocumentKind
  public let subject: String
  public let detailURL: URL
  public let documentVersion: String?
  public let locale: String?
  public let effectiveAt: String?

  public init?(_ agreement: AgreementElement, kind: LegalDocumentKind) {
    guard
      agreement.name == kind.agreementName,
      let detailURL = LegalDocumentURLPolicy.validatedURL(from: agreement.detailLink)
    else { return nil }

    self.kind = kind
    subject = agreement.subject
    self.detailURL = detailURL
    documentVersion = Self.trimmed(agreement.documentVersion, maximumLength: 64)
    locale = Self.trimmed(agreement.locale, maximumLength: 16)
    effectiveAt = Self.trimmed(agreement.effectiveAt, maximumLength: 64)
  }

  private static func trimmed(_ value: String?, maximumLength: Int) -> String? {
    let value = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return value.isEmpty == false && value.count <= maximumLength ? value : nil
  }
}

public enum LegalDocumentError: Error, Equatable {
  case documentUnavailable
}

public enum LegalDocumentURLPolicy {
  public static func validatedURL(from rawValue: String?) -> URL? {
    guard
      let rawValue,
      let components = URLComponents(string: rawValue.trimmingCharacters(in: .whitespacesAndNewlines)),
      components.scheme?.lowercased() == "https",
      components.host?.isEmpty == false,
      components.user == nil,
      components.password == nil,
      let url = components.url
    else { return nil }

    return url
  }

  public static func isSameHTTPSOrigin(_ candidate: URL, as source: URL) -> Bool {
    guard
      let candidate = URLComponents(url: candidate, resolvingAgainstBaseURL: false),
      let source = URLComponents(url: source, resolvingAgainstBaseURL: false),
      candidate.scheme?.lowercased() == "https",
      source.scheme?.lowercased() == "https",
      candidate.user == nil,
      candidate.password == nil,
      source.user == nil,
      source.password == nil,
      candidate.host?.caseInsensitiveCompare(source.host ?? "") == .orderedSame
    else { return false }

    return effectiveHTTPSPort(candidate) == effectiveHTTPSPort(source)
  }

  private static func effectiveHTTPSPort(_ components: URLComponents) -> Int {
    components.port ?? 443
  }
}
