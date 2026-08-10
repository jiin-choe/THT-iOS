import Domain
import Foundation

enum PolicyAgreementSelectionPolicy {
  private static let requiredBaseline = Set([
    LegalDocumentKind.serviceTerms.agreementName,
    LegalDocumentKind.privacyPolicy.agreementName,
    LegalDocumentKind.locationTerms.agreementName
  ])

  static func areRequiredAgreementsSelected(_ rows: [ServiceAgreementRowViewModel]) -> Bool {
    let requiredRows = rows.filter(\.model.isRequired)
    let availableRequiredKeys = Set(requiredRows.map(\.model.name))
    return requiredBaseline.isSubset(of: availableRequiredKeys)
      && requiredRows.allSatisfy(\.isSelected)
  }

  static func togglingRequiredAgreements(
    _ rows: [ServiceAgreementRowViewModel]
  ) -> [ServiceAgreementRowViewModel] {
    let shouldSelect = areRequiredAgreementsSelected(rows) == false
    return rows.map { row in
      guard row.model.isRequired else { return row }
      var mutable = row
      mutable.isSelected = shouldSelect
      return mutable
    }
  }

  static func trustedDetailURL(for row: ServiceAgreementRowViewModel) -> URL? {
    LegalDocumentURLPolicy.validatedURL(from: row.model.detailLink)
  }
}
