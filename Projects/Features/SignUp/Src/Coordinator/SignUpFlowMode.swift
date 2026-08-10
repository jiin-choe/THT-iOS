import Foundation
import Domain

enum SignUpFlowMode: Equatable {
  case legacy
  case syntheticShort(phoneVerificationToken: String)

  static func resolve(
    phoneVerificationToken: String?,
    syntheticShortPreviewEnabled: Bool
  ) -> SignUpFlowMode {
    guard syntheticShortPreviewEnabled,
          let token = phoneVerificationToken?.trimmingCharacters(in: .whitespacesAndNewlines),
          token.isEmpty == false else {
      return .legacy
    }
    return .syntheticShort(phoneVerificationToken: token)
  }

  var isSyntheticShort: Bool {
    if case .syntheticShort = self { return true }
    return false
  }
}

enum ShortSignupProgressPolicy {
  static func hasCompleteAgreementEvidence(_ user: PendingUser) -> Bool {
    let requiredNames = [
      "serviceUseAgree",
      "personalPrivacyInfoAgree",
      "locationServiceAgree"
    ]
    guard requiredNames.allSatisfy({ user.userAgreements[$0] == true }),
          let evidence = user.agreementEvidence,
          evidence.count == SignUpAgreementEvidence.supportedNames.count,
          Set(evidence.map(\.name)) == Set(SignUpAgreementEvidence.supportedNames)
    else { return false }

    return evidence.allSatisfy { item in
      let accepted = user.userAgreements[item.name] == true
      return item.decision == (accepted ? .accepted : .declined)
    }
  }
}
