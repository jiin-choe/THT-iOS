//
//  AppDelegate+Register.swift
//  SignUpInterface
//
//  Created by kangho lee on 5/1/24.
//

import Foundation

import Core

import SignUp
import SignUpInterface
import AuthInterface
import Data
import Domain

extension AppDelegate {
  var container: DIContainer {
    DIContainer.shared
  }

  func registerDependencies() {
    // 데모는 서버 없이 가짜 데이터로 동작하도록 .debug 환경 사용
    let environment: AppEnvironment = .debug
    let provider = ServiceProvider(environment)

    container.register(interface: ProductAnalytics.self) {
      ConsoleProductAnalytics()
    }

    container.register(
      interface: SignUpUseCaseInterface.self,
      implement: {
        SignUpUseCase(
          repository: SignUpRepository(environment),
          emojiRepository: DefaultUserDomainRepository(environment),
          contactService: provider.contactService,
          authService: provider.tokenService,
          fileRepository: FileRepository(),
          imageService: provider.imageService
        )
      }
    )

    container.register(
      interface: UserDomainUseCaseInterface.self,
      implement: {
        DefaultUserDomainUseCase(
          repository: DefaultUserDomainRepository(environment),
          tokenService: provider.tokenService
        )
      })

    container.register(
      interface: LocationUseCaseInterface.self,
      implement: {
        LocationUseCase(
          locationService: provider.locationService,
          kakaoAPIService: KakaoAPIService(environment)
        )
      })
  }
}
