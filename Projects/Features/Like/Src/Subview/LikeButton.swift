//
//  LikeButton.swift
//  Like
//
//  Created by Kanghos on 2/5/25.
//

import UIKit
import DSKit

extension UIButton {
  static func makeCapsuleButton(type: LikeBtnType) -> UIButton {
    let button = UIButton()
    var config = UIButton.Configuration.filled()

    config.cornerStyle = .capsule

    var titleAttribute = AttributedString(type.appearance.title)
    titleAttribute.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
      for: UIFont.thtSubTitle2M
    )
    titleAttribute.foregroundColor = type.appearance.titleColor
    config.baseBackgroundColor = type.appearance.backgroundColor
    config.attributedTitle = titleAttribute

    button.configuration = config
    button.titleLabel?.adjustsFontForContentSizeCategory = true

    return button
  }

  enum LikeBtnType {
    case chat
    case disLike

    struct Appearence {
      let title: String
      let titleColor: UIColor
      let backgroundColor: UIColor
    }

    var appearance: Appearence {
      switch self {
      case .chat:
        return Appearence(
          title: "수락하고 대화",
          titleColor: DSKitAsset.Color.neutral700.color,
          backgroundColor: DSKitAsset.Color.primary500.color)
      case .disLike:
        return Appearence(
          title: "관심 없음",
          titleColor: DSKitAsset.Color.neutral300.color,
          backgroundColor: DSKitAsset.Color.neutral500.color)
      }
    }
  }
}
