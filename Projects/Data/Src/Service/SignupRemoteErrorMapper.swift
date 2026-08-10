import Domain
import Networks

enum SignupRemoteErrorMapper {
  static func map(_ error: Error) -> Error {
    guard case let APIError.withResponse(response) = error else { return error }
    return SignUpError(remoteCode: response.code) ?? error
  }
}
