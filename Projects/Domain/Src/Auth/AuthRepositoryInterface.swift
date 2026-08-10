//
//  AuthRepositoryInterface.swift
//  AuthInterface
//
//  Created by Kanghos on 5/8/24.
//

import Foundation

import RxSwift

public protocol AuthRepositoryInterface {
  func createPhoneChallenge(phoneNumber: String) -> Single<PhoneAuthChallenge>
  func verifyPhoneChallenge(challengeId: String, code: String) -> Single<PhoneAuthVerificationResult>
  func checkAccountStatus(_ verifiedPhone: VerifiedPhoneNumber) -> Single<UserAccountStatus>
  func checkUserExist(phoneNumber: String) -> Single<UserSignUpInfoRes>
}

public protocol SocialLoginRepositoryInterface {
  func kakaoLogin() -> Single<SNSUserInfo>
  func appleLogin() -> Single<SNSUserInfo>
}
