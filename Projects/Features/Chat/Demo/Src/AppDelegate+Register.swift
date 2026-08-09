//
//  AppDelegate+Register.swift
//  ChatInterface
//
//  Created by Kanghos on 2024/01/14.
//

import Foundation

import Core

import Chat
import ChatInterface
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
      interface: UserDomainUseCaseInterface.self,
      implement: {
        DefaultUserDomainUseCase(
          repository: DefaultUserDomainRepository(.debug),
          tokenService: provider.tokenService)
      }
    )

    container.register(
      interface: ChatUseCaseInterface.self,
      implement: {
        DefaultChatUseCase(repository: ChatRepository(.debug))
      }
    )

    container.register(
      interface: TalkUseCaseInterface.self,
      implement: {
        MockTalkUseCase()
      }
    )
  }
}
