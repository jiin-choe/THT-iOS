//
//  CardButton.swift
//  FallingInterface
//
//  Created by SeungMin on 1/11/24.
//

import UIKit

import DSKit

final class CardButton: UIButton {

  let type: CardButtonType

  init(type: CardButtonType) {
    self.type = type
    super.init(frame: .zero)
    let config = defaultButtonConfig()
    configuration = config
    accessibilityLabel = type.accessibilityLabel
    accessibilityHint = type.accessibilityHint
    accessibilityTraits = .button
    configurationUpdateHandler = { button in
      switch self.state {
      case .highlighted:
        button.configuration?.background.backgroundColor = type.highlightedBackgoundColor
        button.configuration?.image = type.highlightedImage
        button.configuration?.background.strokeColor = type.highlightedStrokeColor
      default:
        button.configuration?.background.backgroundColor = type.normalBackgoundColor
        button.configuration?.image = type.normalImage
        button.configuration?.background.strokeColor = type.normalStrokeColor
      }
    }
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  enum CardButtonType {
    case info, reject, like

    var normalImage: UIImage? {
      switch self {
      case .info:
        return DSKitAsset.Image.Icons.cardInfo.image
          .withTintColor(DSKitAsset.Color.neutral50.color)
      case .reject:
        return DSKitAsset.Image.Icons.cardReject.image
          .withTintColor(DSKitAsset.Color.neutral50.color)
      case .like:
        return DSKitAsset.Image.Icons.cardLike.image
          .withTintColor(DSKitAsset.Color.error.color)
      }
    }

    var highlightedImage: UIImage? {
      switch self {
      case .info:
        return DSKitAsset.Image.Icons.cardInfo.image
          .withTintColor(DSKitAsset.Color.neutral50.color)
      case .reject:
        return DSKitAsset.Image.Icons.cardReject.image
          .withTintColor(DSKitAsset.Color.neutral50.color)
      case .like:
        return DSKitAsset.Image.Icons.cardLike.image
          .withTintColor(DSKitAsset.Color.neutral50.color)
      }
    }

    var normalBackgoundColor: UIColor {
      return DSKitAsset.Color.neutral700.color
    }

    var highlightedBackgoundColor: UIColor {
      switch self {
      case .like:
        return DSKitAsset.Color.error.color
      default:
        return DSKitAsset.Color.neutral600.color
      }
    }

    var normalStrokeColor: UIColor {
      return DSKitAsset.Color.neutral50.color
    }

    var highlightedStrokeColor: UIColor {
      switch self {
      case .like:
        return DSKitAsset.Color.error.color
      default:
        return DSKitAsset.Color.neutral600.color
      }
    }

    var accessibilityLabel: String {
      switch self {
      case .info:
        return "상세 정보"
      case .reject:
        return "관심 없음"
      case .like:
        return "좋아요"
      }
    }

    var accessibilityHint: String {
      switch self {
      case .info:
        return "프로필의 소개와 가치관 정보를 열거나 닫습니다."
      case .reject:
        return "이 무디를 넘기고 다음 카드를 봅니다."
      case .like:
        return "이 무디에게 관심을 보냅니다."
      }
    }
  }

  func defaultButtonConfig() -> UIButton.Configuration {
    var config = UIButton.Configuration.plain()
    config.cornerStyle = .capsule
    config.background.strokeWidth = 1.5
    return config
  }
}
