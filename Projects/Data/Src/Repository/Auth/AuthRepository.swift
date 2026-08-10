//
//  AuthRepository.swift
//  Data
//
//  Created by Kanghos on 6/3/24.
//

import Foundation

import Networks

import RxSwift
import RxMoya
import Moya

import Core
import Domain

public typealias AuthRepository = BaseProvider<AuthTarget>

extension AuthRepository: AuthRepositoryInterface {

  public func createPhoneChallenge(phoneNumber: String) -> Single<PhoneAuthChallenge> {
    request(
      type: PhoneAuthChallenge.self,
      target: .createPhoneChallenge(phoneNumber: phoneNumber)
    )
  }

  public func verifyPhoneChallenge(
    challengeId: String,
    code: String
  ) -> Single<PhoneAuthVerificationResult> {
    request(
      type: PhoneAuthVerificationResult.self,
      target: .verifyPhoneChallenge(challengeId: challengeId, code: code)
    )
  }

  public func checkAccountStatus(
    _ verifiedPhone: VerifiedPhoneNumber
  ) -> Single<UserAccountStatus> {
    request(type: UserAccountStatus.self, target: .accountStatus(verifiedPhone))
  }

  public func checkUserExist(phoneNumber: String) -> RxSwift.Single<UserSignUpInfoRes> {
    request(type: UserSignUpInfoRes.self, target: .checkExistence(phoneNumber: phoneNumber))
  }

}
