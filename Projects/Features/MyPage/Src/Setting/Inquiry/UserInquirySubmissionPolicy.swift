import Foundation

struct UserInquirySubmission: Equatable {
  let email: String?
  let content: String
  let isEmailReplyEnabled: Bool
}

enum UserInquirySubmissionError: Error, Equatable {
  case emptyContent
  case contentTooLong
  case invalidEmail
  case emailTooLong

  var message: String {
    switch self {
    case .emptyContent:
      return "문의 내용을 입력해주세요."
    case .contentTooLong:
      return "문의 내용은 2,000자까지 입력할 수 있어요."
    case .invalidEmail:
      return "이메일 형식이 올바르지 않습니다."
    case .emailTooLong:
      return "이메일은 254자까지 입력할 수 있어요."
    }
  }
}

enum UserInquirySubmissionPolicy {
  static let maximumContentLength = 2_000
  static let maximumEmailLength = 254

  static func make(
    emailReplyEnabled: Bool,
    email: String,
    content: String
  ) -> Result<UserInquirySubmission, UserInquirySubmissionError> {
    let normalizedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
    guard normalizedContent.isEmpty == false else { return .failure(.emptyContent) }
    guard normalizedContent.count <= maximumContentLength else { return .failure(.contentTooLong) }

    guard emailReplyEnabled else {
      return .success(
        UserInquirySubmission(
          email: nil,
          content: normalizedContent,
          isEmailReplyEnabled: false
        )
      )
    }

    let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
    guard normalizedEmail.count <= maximumEmailLength else { return .failure(.emailTooLong) }
    guard normalizedEmail.count > 5, normalizedEmail.emailValidation() else {
      return .failure(.invalidEmail)
    }

    return .success(
      UserInquirySubmission(
        email: normalizedEmail,
        content: normalizedContent,
        isEmailReplyEnabled: true
      )
    )
  }
}
