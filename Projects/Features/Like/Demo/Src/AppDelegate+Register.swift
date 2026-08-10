//
//  AppDelegate+Register.swift
//  Like
//
//  Created by Kanghos on 2023/12/20.
//
import Foundation

import Core
import Data
import Domain

import LikeInterface
import Like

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
      interface: LikeUseCaseInterface.self,
      implement: {
        if UserDefaults.standard.bool(forKey: "renewalPreview") {
          return LikeRenewalPreviewUseCase(
            step: UserDefaults.standard.string(forKey: "renewalStep") ?? "list"
          )
        }
        return LikeUseCase(
          repository: LikeRepository(provider.environment)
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
      interface: ChatUseCaseInterface.self,
      implement: {
        DefaultChatUseCase(repository: ChatRepository(provider.environment))
      })

    container.register(
      interface: TalkUseCaseInterface.self,
      implement: {
        MockTalkUseCase()
      })
  }
}
