//
//  LikeListinfo.swift
//  LikeInterface
//
//  Created by Kanghos on 2023/12/20.
//

import Foundation

public struct LikeListinfo {
  public let likeList: [Like]
  public let size: Int
  public let lastFallingTopicIdx: Int?
  public let lastLikeIdx: Int?

  public init(
    likeList: [Like],
    size: Int,
    lastFallingTopicIdx: Int?,
    lastLikeIdx: Int?
  ) {
    self.likeList = likeList
    self.size = size
    self.lastFallingTopicIdx = lastFallingTopicIdx
    self.lastLikeIdx = lastLikeIdx
  }

  public var nextCursor: LikeListCursor? {
    guard
      let lastFallingTopicIdx,
      let lastLikeIdx,
      lastFallingTopicIdx > 0,
      lastLikeIdx > 0
    else {
      return nil
    }
    return LikeListCursor(
      fallingTopicIndex: lastFallingTopicIdx,
      likeIndex: lastLikeIdx
    )
  }
}

public struct LikeListCursor: Equatable {
  public let fallingTopicIndex: Int
  public let likeIndex: Int

  public init(fallingTopicIndex: Int, likeIndex: Int) {
    self.fallingTopicIndex = fallingTopicIndex
    self.likeIndex = likeIndex
  }
}
