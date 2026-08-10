//
//  SignUpTarget.swift
//  Data
//
//  Created by kangho lee on 5/1/24.
//

import Foundation

import Networks

import Moya
import Domain

public enum SignUpTarget {
  case checkNickname(nickname: String)
  case agreement
  case requestSignupPhotoUpload(SignupPhotoUploadRequest)
  case completeSignupPhotoUpload(uploadId: String, request: CompleteSignupPhotoUploadRequest)
}

extension SignUpTarget: BaseTargetType {

  public var path: String {
    switch self {

    case .checkNickname(let nickname):
      return "users/join/nick-name/duplicate-check/\(nickname)"
    case .agreement:
      return "users/join/agreements/main-category"
    case .requestSignupPhotoUpload:
      return "users/join/profile-photo-uploads"
    case let .completeSignupPhotoUpload(uploadId, _):
      return "users/join/profile-photo-uploads/\(uploadId)/complete"
    }
  }

  public var method: Moya.Method {
    switch self {
    case .checkNickname, .agreement: return .get
    case .requestSignupPhotoUpload, .completeSignupPhotoUpload: return .post
    }
  }

  // Request의 파라미터를 결정한다.
  public var task: Task {
    switch self {
    case let .requestSignupPhotoUpload(request):
      return .requestJSONEncodable(request)
    case let .completeSignupPhotoUpload(_, request):
      return .requestJSONEncodable(request)
    case .checkNickname, .agreement:
      return .requestPlain
    }
  }
}
