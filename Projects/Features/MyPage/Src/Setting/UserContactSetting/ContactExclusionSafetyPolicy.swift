import Foundation

enum ContactExclusionStatus: Equatable {
  case loading
  case loaded(Int)
  case unavailable
}

struct ContactExclusionPresentation: Equatable {
  let statusText: String
  let footerText: String
  let contactReadAllowed: Bool
  let uploadAllowed: Bool
}

enum ContactExclusionSafetyPolicy {
  static func make(status: ContactExclusionStatus) -> ContactExclusionPresentation {
    let statusText: String
    switch status {
    case .loading:
      statusText = "기존 제외 설정을 확인 중이에요"
    case let .loaded(count):
      statusText = "기존 제외 설정 \(max(0, count))명"
    case .unavailable:
      statusText = "기존 제외 설정을 확인할 수 없어요"
    }

    return ContactExclusionPresentation(
      statusText: statusText,
      footerText: "현재 버전은 기기 연락처를 읽거나 서버로 보내지 않아요. 새 연락처 제외 기능은 개인정보 처리 방식이 준비된 뒤 제공할 예정이에요.",
      contactReadAllowed: false,
      uploadAllowed: false
    )
  }
}
