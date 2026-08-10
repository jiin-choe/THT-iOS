import XCTest

import Domain

final class ShortSignUpRequestTest: XCTestCase {
  func testPhotoUploadRequestContainsMetadataButNeverImageBytes() throws {
    let request = SignupPhotoUploadRequest(
      phoneVerificationToken: "synthetic-phone-proof",
      phoneNumber: "01000000000",
      clientMutationId: "mutation-1",
      slot: 1,
      contentType: .jpeg,
      byteSize: 4
    )
    let encoded = try JSONEncoder().encode(request)
    let json = try XCTUnwrap(
      JSONSerialization.jsonObject(with: encoded) as? [String: Any]
    )

    XCTAssertEqual(json["byteSize"] as? Int, 4)
    XCTAssertEqual(json["contentType"] as? String, "IMAGE_JPEG")
    XCTAssertNil(json["data"])
    XCTAssertNil(json["image"])
    XCTAssertNil(json["bytes"])
  }

  func testPhotoUploadSessionMustBeSyntheticAndWithinServerLimits() {
    let request = SignupPhotoUploadRequest(
      phoneVerificationToken: "synthetic-phone-proof",
      phoneNumber: "01000000000",
      clientMutationId: "mutation-1",
      slot: 1,
      contentType: .jpeg,
      byteSize: 1_024
    )
    let valid = SignupPhotoUploadSession(
      version: "2026-08-05",
      uploadId: "upload-1",
      status: "READY",
      uploadMethod: "SYNTHETIC",
      expiresAt: "2026-08-10T12:00:00Z",
      maxBytes: 5_242_880,
      acceptedContentTypes: [.jpeg],
      bytesTransferred: false
    )

    XCTAssertTrue(SignupPhotoBootstrapContract.accepts(valid, request: request))
    XCTAssertFalse(SignupPhotoBootstrapContract.accepts(
      replacing(valid, uploadMethod: "PRESIGNED_PUT"),
      request: request
    ))
    XCTAssertFalse(SignupPhotoBootstrapContract.accepts(
      replacing(valid, bytesTransferred: true),
      request: request
    ))
  }

  func testPhotoBootstrapAssetMustMatchUploadAndRemainSynthetic() {
    let valid = SignupPhotoBootstrapAsset(
      version: "2026-08-05",
      uploadId: "upload-1",
      status: "APPROVED",
      moderationStatus: "SYNTHETIC_APPROVED",
      bootstrapAssetId: "bootstrap-1",
      servingUrl: "http://127.0.0.1:8123/profiles/bootstrap-1",
      canClaimAtSignup: true,
      expiresAt: "2026-08-10T12:00:00Z",
      bytesTransferred: false
    )

    XCTAssertEqual(
      SignupPhotoBootstrapContract.bootstrapId(from: valid, uploadId: "upload-1"),
      "bootstrap-1"
    )
    XCTAssertNil(SignupPhotoBootstrapContract.bootstrapId(from: valid, uploadId: "upload-2"))
    XCTAssertNil(SignupPhotoBootstrapContract.bootstrapId(
      from: replacing(valid, bytesTransferred: true),
      uploadId: "upload-1"
    ))
  }

  func testRequestContainsOnlyRequiredSignupDataAndCoarseRegion() throws {
    var user = makePendingUser()
    user.introduction = "요청에 포함되면 안 되는 선택 자기소개"
    user.tall = 180
    user.interestsList = [1, 2, 3]

    let request = try XCTUnwrap(ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: "synthetic-phone-proof",
      profilePhotoBootstrapIds: ["synthetic-bootstrap-asset"]
    ))
    let json = try XCTUnwrap(
      JSONSerialization.jsonObject(with: JSONEncoder().encode(request)) as? [String: Any]
    )
    let location = try XCTUnwrap(json["locationRequest"] as? [String: Any])

    XCTAssertEqual(request.phoneNumber, "01000000000")
    XCTAssertEqual(request.email, nil)
    XCTAssertEqual(request.profilePhotoBootstrapIds, ["synthetic-bootstrap-asset"])
    XCTAssertNil(request.photoList)
    XCTAssertEqual(location["address"] as? String, "서울특별시 마포구")
    XCTAssertEqual(location["regionCode"] as? Int, 11440)
    XCTAssertNil(location["lat"])
    XCTAssertNil(location["lon"])
    XCTAssertNil(json["introduction"])
    XCTAssertNil(json["tall"])
    XCTAssertNil(json["interestList"])
    XCTAssertNil(json["idealTypeList"])
    XCTAssertNil(json["contacts"])
    XCTAssertNil(json["deviceKey"])
  }

  func testRequestRequiresVersionedEvidenceForAllFourAgreements() {
    var user = makePendingUser()
    user.agreementEvidence = nil

    XCTAssertNil(ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: "synthetic-phone-proof",
      profilePhotoBootstrapIds: ["synthetic-bootstrap-asset"]
    ))
  }

  func testRequestRejectsMissingLocationAgreement() {
    var user = makePendingUser()
    user.userAgreements["locationServiceAgree"] = false

    XCTAssertNil(ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: "synthetic-phone-proof",
      profilePhotoBootstrapIds: ["synthetic-bootstrap-asset"]
    ))
  }

  func testRequestRejectsDuplicateOrBlankBootstrapAssets() {
    let user = makePendingUser()

    XCTAssertNil(ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: "synthetic-phone-proof",
      profilePhotoBootstrapIds: ["same", "same"]
    ))
    XCTAssertNil(ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: "synthetic-phone-proof",
      profilePhotoBootstrapIds: [" "]
    ))
  }

  func testEvidenceFactoryRequiresCompleteVersionedCatalog() throws {
    let evidence = try XCTUnwrap(SignUpAgreementEvidence.make(from: makeAgreementRows()))

    XCTAssertEqual(evidence.map(\.name), SignUpAgreementEvidence.supportedNames)
    XCTAssertEqual(
      evidence.first(where: { $0.name == "marketingAgree" })?.decision,
      .declined
    )

    var incomplete = makeAgreementRows()
    incomplete.removeLast()
    XCTAssertNil(SignUpAgreementEvidence.make(from: incomplete))
  }

  private func makePendingUser() -> PendingUser {
    PendingUser(
      phoneNumber: "010 0000 0000",
      name: "FallingPreview",
      birthday: "2002.01.01",
      address: LocationReq(
        address: "서울특별시 마포구",
        regionCode: 11440,
        lat: 37.0,
        lon: 127.0
      ),
      email: " ",
      gender: .male,
      preferGender: .female,
      userAgreements: [
        "serviceUseAgree": true,
        "personalPrivacyInfoAgree": true,
        "locationServiceAgree": true,
        "marketingAgree": false
      ],
      agreementEvidence: SignUpAgreementEvidence.make(from: makeAgreementRows())
    )
  }

  private func replacing(
    _ session: SignupPhotoUploadSession,
    uploadMethod: String? = nil,
    bytesTransferred: Bool? = nil
  ) -> SignupPhotoUploadSession {
    SignupPhotoUploadSession(
      version: session.version,
      uploadId: session.uploadId,
      status: session.status,
      uploadMethod: uploadMethod ?? session.uploadMethod,
      expiresAt: session.expiresAt,
      maxBytes: session.maxBytes,
      acceptedContentTypes: session.acceptedContentTypes,
      bytesTransferred: bytesTransferred ?? session.bytesTransferred
    )
  }

  private func replacing(
    _ asset: SignupPhotoBootstrapAsset,
    bytesTransferred: Bool
  ) -> SignupPhotoBootstrapAsset {
    SignupPhotoBootstrapAsset(
      version: asset.version,
      uploadId: asset.uploadId,
      status: asset.status,
      moderationStatus: asset.moderationStatus,
      bootstrapAssetId: asset.bootstrapAssetId,
      servingUrl: asset.servingUrl,
      canClaimAtSignup: asset.canClaimAtSignup,
      expiresAt: asset.expiresAt,
      bytesTransferred: bytesTransferred
    )
  }

  private func makeAgreementRows() -> [ServiceAgreementRowViewModel] {
    SignUpAgreementEvidence.supportedNames.map { name in
      ServiceAgreementRowViewModel(
        model: AgreementElement(
          name: name,
          subject: name,
          isRequired: name != "marketingAgree",
          description: nil,
          detailLink: "https://legal.falling.test/\(name)",
          documentVersion: "preview-2026-08-05.1",
          locale: "ko-KR",
          effectiveAt: "2026-08-05T00:00:00Z"
        ),
        isSelected: name != "marketingAgree"
      )
    }
  }
}
