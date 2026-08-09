//
//  AppBuilder.swift
//  ChatInterface
//
//  Created by Kanghos on 2024/01/14.
//

import UIKit

import Core
import DSKit

import Chat
import ChatInterface
import ChatRoom
import ChatRoomInterface
import Domain

public protocol AppRootBuildable {
  func build() -> LaunchCoordinating
}

public final class AppRootBuilder: AppRootBuildable {
  public init() { }
  @Injected var talkUseCase: TalkUseCaseInterface
  @Injected var chatUseCase: ChatUseCaseInterface
  @Injected var userUseCase: UserDomainUseCaseInterface

  lazy var chatRoomBuilder: ChatRoomBuildable = {
    ChatRoomBuilder(ChatRoomFactory(
      talkUseCase: talkUseCase,
      userUseCase: userUseCase,
      chatUseCase: chatUseCase
    ))
  }()

  lazy var chatBuildable: ChatBuildable = {
    ChatBuilder(
      chatRoomBuilder: chatRoomBuilder,
      factory: ChatFactory(
        chatRoomBuilder: chatRoomBuilder,
        chatUseCase: chatUseCase
      )
    )
  }()

  public func build() -> LaunchCoordinating {

    let viewController = TFLaunchViewController()

    let coordinator = AppCoordinator(
      viewControllable: viewController,
      chatBuildable: self.chatBuildable
    )
    return coordinator
  }
}
