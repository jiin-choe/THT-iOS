//
//  AuthTarget.swift
//  Data
//
//  Created by Kanghos on 6/3/24.
//

import Foundation

import Networks
import Domain

import Moya

public enum AuthTarget {
  case createPhoneChallenge(phoneNumber: String)
  case verifyPhoneChallenge(challengeId: String, code: String)
  case accountStatus(VerifiedPhoneNumber)
  case checkExistence(phoneNumber: String)
}

extension AuthTarget: BaseTargetType {

  public var path: String {
    switch self {
    case .createPhoneChallenge:
      return "users/join/phone-challenges"
    case let .verifyPhoneChallenge(challengeId, _):
      return "users/join/phone-challenges/\(challengeId)/verify"
    case .accountStatus:
      return "users/join/account-status"
    case .checkExistence(let phoneNumber):
      return "users/join/exist/user-info/\(phoneNumber)"
    }
  }

  public var method: Moya.Method {
    switch self {
    case .createPhoneChallenge, .verifyPhoneChallenge, .accountStatus: return .post
    case .checkExistence: return .get
    }
  }

  public var headers: [String : String]? {
    return nil
  }

  // Request의 파라미터를 결정한다.
  public var task: Task {
    switch self {
    case let .createPhoneChallenge(phoneNumber):
      return .requestJSONEncodable(["phoneNumber": phoneNumber.filter(\.isNumber)])
    case let .verifyPhoneChallenge(_, code):
      return .requestJSONEncodable(["code": code])
    case let .accountStatus(verifiedPhone):
      return .requestJSONEncodable([
        "phoneNumber": verifiedPhone.phoneNumber,
        "phoneVerificationToken": verifiedPhone.verificationToken
      ])
    case .checkExistence:
      return .requestPlain
    }
  }

  public var sampleData: Data {
    switch self {
    case .createPhoneChallenge:
      return Data("""
      {"challengeId":"synthetic-ios-challenge","expiresInSeconds":180,"resendAfterSeconds":30}
      """.utf8)
    case let .verifyPhoneChallenge(_, code):
      return code == "123456"
        ? Data("""
        {"verified":true,"verificationToken":"synthetic-ios-phone-proof"}
        """.utf8)
        : Data("""
        {"verified":false,"verificationToken":null}
        """.utf8)
    case .accountStatus:
      return Data("""
      {"isSignUp":false}
      """.utf8)
    case .checkExistence:
      return Data("""
{"isSignUp":true,"typeList":["NORMAL","KAKAO", "APPLE"]}
""".utf8)
    }
  }
}
