//
//  AppRootBuilder.swift
//  Feature
//
//  Created by Kanghos on 2023/12/06.
//

import UIKit

import DSKit

import Like
import LikeInterface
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
  @Injected var likeUseCase: LikeUseCaseInterface

  lazy var chatRoomBuilder: ChatRoomBuildable = {
    ChatRoomBuilder(ChatRoomFactory(
      talkUseCase: talkUseCase,
      userUseCase: userUseCase,
      chatUseCase: chatUseCase
    ))
  }()

  lazy var likeBuildable: LikeBuildable = {
    LikeBuilder(
      chatRoomBuilder: chatRoomBuilder,
      factory: LikeFactory(
        chatRoomBuilder: chatRoomBuilder,
        userUseCase: userUseCase,
        likeUseCase: likeUseCase
      ))
  }()

  public func build() -> LaunchCoordinating {

    let viewController = NavigationViewControllable(rootViewControllable: TFLaunchViewController())

    let coordinator = AppCoordinator(
      viewControllable: viewController,
      likeBuildable: self.likeBuildable
    )
    return coordinator
  }
}
