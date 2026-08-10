//
//  TokenProviderTarget.swift
//  Data
//
//  Created by Kanghos on 6/5/24.
//

import Foundation

import Networks

import Moya
import Domain

public enum TokenProviderTarget {
  case login(VerifiedPhoneNumber, deviceKey: String)
  case loginSNS(request: SNSUserInfo.LoginRequest)
  case refresh(Token)
  case signUp(SignUpReq)
  case signUpShort(ShortSignUpReq)
  case signUpSNS(SNSUserInfo.SignUpRequest)
}

extension TokenProviderTarget: BaseTargetType {

  public var path: String {
    switch self {
    case .login:
      return "users/login/normal"
    case .loginSNS:
      return "users/login/sns"
    case .refresh:
      return "users/login/refresh"
    case .signUp:
      return "users/join/signup"
    case .signUpShort:
      return "users/join/signup/short"
    case .signUpSNS:
      return "users/join/signup/sns"
    }
  }

  public var method: Moya.Method {
    switch self {
    default: return .post
    }
  }

  // Request의 파라미터를 결정한다.
  public var task: Task {
    switch self {
    case let .login(verifiedPhone, deviceKey):
      let request = LoginReq(
        phoneVerificationToken: verifiedPhone.verificationToken,
        phoneNumber: verifiedPhone.phoneNumber,
        deviceKey: deviceKey
      )
      return .requestParameters(parameters: request.toDictionary(), encoding: JSONEncoding.default)
    case let .loginSNS(snsDTO):
      return .requestParameters(parameters: snsDTO.toDictionary(), encoding: JSONEncoding.default)
    case let .refresh(token):
      return .requestParameters(parameters: token.toDictionary(), encoding: JSONEncoding.default)
    case let .signUp(request):
      return .requestJSONEncodable(request)
    case let .signUpShort(request):
      return .requestJSONEncodable(request)
    case let .signUpSNS(request):
      return .requestJSONEncodable(request)
    }
  }
}

extension TokenProviderTarget {
  public var sampleData: Data {

    Data("""
{
"accessToken":"preview.invalid.token","accessTokenExpiresIn":4102444800000,"userUuid":"00000000-0000-4000-8000-000000000003"
}
""".utf8)
  }
}
