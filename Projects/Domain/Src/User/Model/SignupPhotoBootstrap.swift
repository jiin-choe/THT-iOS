import Foundation

public enum SignupPhotoContentType: String, Codable, CaseIterable {
  case jpeg = "IMAGE_JPEG"
  case png = "IMAGE_PNG"
  case webp = "IMAGE_WEBP"
}

public struct SignupPhotoUploadRequest: Encodable, Equatable {
  public let phoneVerificationToken: String
  public let phoneNumber: String
  public let clientMutationId: String
  public let slot: Int
  public let contentType: SignupPhotoContentType
  public let byteSize: Int64

  public init(
    phoneVerificationToken: String,
    phoneNumber: String,
    clientMutationId: String,
    slot: Int,
    contentType: SignupPhotoContentType,
    byteSize: Int64
  ) {
    self.phoneVerificationToken = phoneVerificationToken
    self.phoneNumber = phoneNumber
    self.clientMutationId = clientMutationId
    self.slot = slot
    self.contentType = contentType
    self.byteSize = byteSize
  }
}

public struct CompleteSignupPhotoUploadRequest: Encodable, Equatable {
  public let phoneVerificationToken: String
  public let phoneNumber: String
  public let clientMutationId: String

  public init(
    phoneVerificationToken: String,
    phoneNumber: String,
    clientMutationId: String
  ) {
    self.phoneVerificationToken = phoneVerificationToken
    self.phoneNumber = phoneNumber
    self.clientMutationId = clientMutationId
  }
}

public struct SignupPhotoUploadSession: Decodable, Equatable {
  public let version: String
  public let uploadId: String
  public let status: String
  public let uploadMethod: String
  public let expiresAt: String
  public let maxBytes: Int64
  public let acceptedContentTypes: [SignupPhotoContentType]
  public let bytesTransferred: Bool

  public init(
    version: String,
    uploadId: String,
    status: String,
    uploadMethod: String,
    expiresAt: String,
    maxBytes: Int64,
    acceptedContentTypes: [SignupPhotoContentType],
    bytesTransferred: Bool
  ) {
    self.version = version
    self.uploadId = uploadId
    self.status = status
    self.uploadMethod = uploadMethod
    self.expiresAt = expiresAt
    self.maxBytes = maxBytes
    self.acceptedContentTypes = acceptedContentTypes
    self.bytesTransferred = bytesTransferred
  }
}

public struct SignupPhotoBootstrapAsset: Decodable, Equatable {
  public let version: String
  public let uploadId: String
  public let status: String
  public let moderationStatus: String
  public let bootstrapAssetId: String
  public let servingUrl: String
  public let canClaimAtSignup: Bool
  public let expiresAt: String
  public let bytesTransferred: Bool

  public init(
    version: String,
    uploadId: String,
    status: String,
    moderationStatus: String,
    bootstrapAssetId: String,
    servingUrl: String,
    canClaimAtSignup: Bool,
    expiresAt: String,
    bytesTransferred: Bool
  ) {
    self.version = version
    self.uploadId = uploadId
    self.status = status
    self.moderationStatus = moderationStatus
    self.bootstrapAssetId = bootstrapAssetId
    self.servingUrl = servingUrl
    self.canClaimAtSignup = canClaimAtSignup
    self.expiresAt = expiresAt
    self.bytesTransferred = bytesTransferred
  }
}

public enum SignupPhotoBootstrapContract {
  public static func accepts(
    _ session: SignupPhotoUploadSession,
    request: SignupPhotoUploadRequest
  ) -> Bool {
    session.status == "READY"
      && session.uploadMethod == "SYNTHETIC"
      && session.bytesTransferred == false
      && session.uploadId.isEmpty == false
      && request.slot >= 1
      && request.slot <= 3
      && request.byteSize > 0
      && request.byteSize <= session.maxBytes
      && session.acceptedContentTypes.contains(request.contentType)
  }

  public static func bootstrapId(
    from asset: SignupPhotoBootstrapAsset,
    uploadId: String
  ) -> String? {
    let bootstrapId = asset.bootstrapAssetId.trimmingCharacters(in: .whitespacesAndNewlines)
    guard
      asset.uploadId == uploadId,
      asset.status == "APPROVED",
      asset.moderationStatus == "SYNTHETIC_APPROVED",
      asset.canClaimAtSignup,
      asset.bytesTransferred == false,
      bootstrapId.isEmpty == false,
      bootstrapId.count <= 64
    else { return nil }
    return bootstrapId
  }
}
