import Foundation

struct AccountWithdrawalSubmission: Equatable {
  let reason: String
  let feedback: String
}

enum AccountWithdrawalValidationError: Error, Equatable {
  case missingReasonOrFeedback
  case reasonTooLong
  case feedbackTooLong

  var message: String {
    switch self {
    case .missingReasonOrFeedback:
      return "탈퇴 사유를 선택하거나 의견을 입력해주세요."
    case .reasonTooLong:
      return "탈퇴 사유는 100자 이내로 입력해주세요."
    case .feedbackTooLong:
      return "추가 의견은 500자 이내로 입력해주세요."
    }
  }
}

enum AccountWithdrawalSubmissionPolicy {
  static let requiresExplicitConfirmation = true

  static func make(
    selectedReason: String?,
    feedback: String
  ) -> Result<AccountWithdrawalSubmission, AccountWithdrawalValidationError> {
    let reason = selectedReason?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let feedback = feedback.trimmingCharacters(in: .whitespacesAndNewlines)

    guard reason.isEmpty == false || feedback.isEmpty == false else {
      return .failure(.missingReasonOrFeedback)
    }

    let requestReason = reason.isEmpty ? "기타" : reason
    guard requestReason.count <= 100 else {
      return .failure(.reasonTooLong)
    }
    guard feedback.count <= 500 else {
      return .failure(.feedbackTooLong)
    }

    return .success(AccountWithdrawalSubmission(reason: requestReason, feedback: feedback))
  }
}

enum AccountWithdrawalConfirmationGate {
  static func makeConfirmation(
    submission: AccountWithdrawalSubmission,
    onConfirmed: @escaping (AccountWithdrawalSubmission) -> Void
  ) -> () -> Void {
    { onConfirmed(submission) }
  }
}
