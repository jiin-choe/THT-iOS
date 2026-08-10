//
//  AuthServiceType.swift
//  AuthInterface
//
//  Created by Kanghos on 7/9/24.
//

import Foundation

import RxSwift


public protocol TokenServiceType {
  func clear()
  func login() -> Single<Void>
  func login(_ verifiedPhone: VerifiedPhoneNumber) -> Single<Void>
  func loginSNS(_ user: SNSUserInfo) -> Single<Void>
  func signUpSNS(_ user: SNSUserInfo) -> Single<Void>
  func signUp(_ user: PendingUser, contacts: [ContactType], urls: [String]) -> Single<Void>
  func signUpShort(_ request: ShortSignUpReq) -> Single<ShortSignUpResponse>
  func getToken() -> Token?

  @discardableResult
  func refreshToken() async throws -> Token
}
