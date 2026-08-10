import Foundation

public struct SignUpAgreementEvidence: Codable, Equatable {
  public enum Decision: String, Codable {
    case accepted = "ACCEPTED"
    case declined = "DECLINED"
  }

  public static let supportedNames = [
    "locationServiceAgree",
    "marketingAgree",
    "personalPrivacyInfoAgree",
    "serviceUseAgree"
  ]

  public let name: String
  public let documentVersion: String
  public let locale: String
  public let decision: Decision

  public init?(
    name: String,
    documentVersion: String,
    locale: String,
    decision: Decision
  ) {
    let documentVersion = documentVersion.trimmingCharacters(in: .whitespacesAndNewlines)
    let locale = locale.trimmingCharacters(in: .whitespacesAndNewlines)
    guard
      Self.supportedNames.contains(name),
      documentVersion.isEmpty == false,
      documentVersion.count <= 64,
      locale.isEmpty == false,
      locale.count <= 16
    else { return nil }

    self.name = name
    self.documentVersion = documentVersion
    self.locale = locale
    self.decision = decision
  }

  public static func make(
    from rows: [ServiceAgreementRowViewModel]
  ) -> [SignUpAgreementEvidence]? {
    let supportedRows = rows.filter { supportedNames.contains($0.model.name) }
    guard
      supportedRows.count == supportedNames.count,
      Set(supportedRows.map(\.model.name)) == Set(supportedNames)
    else { return nil }

    let evidence = supportedRows.compactMap { row -> SignUpAgreementEvidence? in
      guard let version = row.model.documentVersion, let locale = row.model.locale else {
        return nil
      }
      return SignUpAgreementEvidence(
        name: row.model.name,
        documentVersion: version,
        locale: locale,
        decision: row.isSelected ? .accepted : .declined
      )
    }
    guard evidence.count == supportedNames.count else { return nil }
    return evidence.sorted { $0.name < $1.name }
  }
}
