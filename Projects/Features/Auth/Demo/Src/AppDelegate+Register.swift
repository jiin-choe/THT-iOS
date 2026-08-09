//
//  AppDelegate+Register.swift
//  AuthDemo
//
//  Created by Kanghos on 6/3/24.
//

import Foundation

import Core

import SignUp
import SignUpInterface
import AuthInterface
import Auth
import Data
import Domain

extension AppDelegate {
  var container: DIContainer {
    DIContainer.shared
  }

  func registerDependencies() {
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
      interface: AuthUseCaseInterface.self,
      implement: {
        AuthUseCase(
          authRepository: AuthRepository(environment),
          tokenService: provider.tokenService,
          socialService: SocialLoginRepository()
        )
      })

    container.register(
      interface: MyPageUseCaseInterface.self,
      implement: {
        MyPageUseCase(
          repository: UserRepository(provider.environment),
          contactsService: provider.contactService,
          authService: provider.tokenService,
          imageService: provider.imageService
        )
      })
  }
}
