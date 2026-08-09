//
//  SocailRepository.swift
//  Data
//
//  Created by Kanghos on 2/15/25.
//  Copyright © 2025 THT. All rights reserved.
//

import Foundation
import AuthenticationServices

import Domain

import KakaoSDKAuth
import KakaoSDKCommon
import KakaoSDKUser

import Core

import RxSwift

public final class SocialLoginRepository: SocialLoginRepositoryInterface {
  private let appleService = AppleLogincService()
  public init() { }
  public func kakaoLogin() -> Single<SNSUserInfo> {
      .create { observer in
        if (UserApi.isKakaoTalkLoginAvailable()) {
          UserApi.shared.loginWithKakaoTalk { token, error in
            if let error {
              return observer(.failure(error))
            }

            guard let _ = token else {
              return observer(.failure(AuthError.invalidSNSUser))
            }
            UserApi.shared.me { user, error in
              if let error {
                observer(.failure(error))
              }
              guard
                let user,
                let id = user.id,
                let phoneNumber = user.kakaoAccount?.phoneNumber?.sanitizedPhoneNumber(),
                let email = user.kakaoAccount?.email
              else {
                return observer(.failure(AuthError.invalidSNSUser))
              }
              return observer(.success(
                SNSUserInfo(snsType: .kakao, id: String(id), email: email, phoneNumber: phoneNumber)
              ))
            }
          }
        } else {
          observer(.failure(AuthError.canNotOpenSNSURL))
        }
        return Disposables.create { }
      }
  }

}

// MARK: Apple

extension SocialLoginRepository {

  public func appleLogin() -> Single<SNSUserInfo> {
    let id = UserDefaultRepository.shared.fetch(for: .appleID, type: String.self)
    appleService.appleLogin(id: id)

    return appleService.publisher
  }
}

final class AppleLogincService: NSObject {

  override init() {
    super.init()
  }

  private let _publisher = RxSwift.PublishSubject<SNSUserInfo>()

  public var publisher: RxSwift.Single<SNSUserInfo> {
    _publisher.asSingle()
  }

  func appleLogin(id: String?) {
    if let id {
      return checkNeedSignUp(id: id)
    }
    return signUp()
  }

  func signUp() {
    let request = ASAuthorizationAppleIDProvider().createRequest()
    request.requestedScopes = [.email, .fullName]

    let controller = ASAuthorizationController(authorizationRequests: [request])
    controller.delegate = self

    controller.performRequests()
  }

  func checkNeedSignUp(id: String) {
    ASAuthorizationAppleIDProvider().getCredentialState(
      forUserID: id) { [weak self] credentailState, error in
        if error != nil {
          self?._publisher.onError(AuthError.custom("Apple 로그인 상태를 확인할 수 없습니다. 다시 시도해 주세요."))
          self?._publisher.onCompleted()
          return
        }
        switch credentailState {
        case .revoked, .notFound:
          self?.signUp()
        case .authorized:
          self?.signUp()
        case .transferred:
          self?._publisher.onError(AuthError.custom("Apple 계정 이전 상태를 확인할 수 없습니다. 다시 로그인해 주세요."))
          self?._publisher.onCompleted()
        @unknown default:
          self?._publisher.onError(AuthError.custom("Apple 로그인 상태를 확인할 수 없습니다. 다시 시도해 주세요."))
          self?._publisher.onCompleted()
        }
      }
  }
}

extension AppleLogincService: ASAuthorizationControllerDelegate {

  public func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: any Error) {
    _publisher.onError(AuthError.custom("Apple 로그인을 완료하지 못했습니다. 잠시 후 다시 시도해 주세요."))
    _publisher.onCompleted()
  }

  public func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
      _publisher.onError(AuthError.custom("Apple 로그인 정보를 확인하지 못했습니다. 다시 시도해 주세요."))
      _publisher.onCompleted()
      return
    }

    guard let idTokenData = credential.identityToken,
          String(data: idTokenData, encoding: .utf8) != nil else {
      _publisher.onError(AuthError.custom("Apple 로그인 인증 정보를 확인하지 못했습니다. 다시 시도해 주세요."))
      _publisher.onCompleted()
      return
    }

    // 6자리 코드
    guard let authCodeData = credential.authorizationCode,
          String(data: authCodeData, encoding: .utf8) != nil else {
      _publisher.onError(AuthError.custom("Apple 로그인 인증 정보를 확인하지 못했습니다. 다시 시도해 주세요."))
      _publisher.onCompleted()
      return
    }

    let user = credential.user // UUID
    let email = credential.email ?? ""

    UserDefaultRepository.shared.save(user, key: .appleID)

    _publisher.onNext(SNSUserInfo(snsType: .apple, id: user, email: email, phoneNumber: ""))
    _publisher.onCompleted()
  }
}
