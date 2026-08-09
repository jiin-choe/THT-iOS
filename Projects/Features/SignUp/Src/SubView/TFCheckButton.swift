//
//  TFCheckButton.swift
//  SignUp
//
//  Created by Kanghos on 5/30/24.
//

import UIKit

import RxSwift

import DSKit

final class TFCheckButton: UIButton {

  init(btnTitle: String, initialStatus: Bool) {
    super.init(frame: .zero)
    makeUI(title: btnTitle)
    updateColors(status: initialStatus)
  }
  
  required init?(coder: NSCoder) {
    super.init(coder: coder)
    makeUI(title: title(for: .normal) ?? "")
    updateColors(status: isSelected)
  }

  override var isHighlighted: Bool {
    didSet {
      if isHighlighted {
        UIView.animate(withDuration: 0.1) {
          self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
      } else {
        UIView.animate(withDuration: 0.1) {
          self.transform = .identity
        }
      }
    }
  }

  func makeUI(title: String) {
    setTitleColor(DSKitAsset.Color.neutral50.color, for: .normal)
    self.setTitle(title, for: .normal)
    if #available(iOS 15.0, *) {
      var configuration = UIButton.Configuration.plain()
      configuration.title = title
      configuration.baseForegroundColor = DSKitAsset.Color.neutral50.color
      configuration.imagePadding = 12
      configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 24, bottom: 0, trailing: 24)
      self.configuration = configuration
      self.contentHorizontalAlignment = .leading
    } else {
      self.imageEdgeInsets = UIEdgeInsets(top: 0, left: -200, bottom: 0, right: 0)
      self.titleEdgeInsets = UIEdgeInsets(top: 0, left: -30, bottom: 0, right: 0)
    }

    self.layer.cornerRadius = 16
    self.layer.masksToBounds = true
  }

  /// update CTA button color by status
  func updateColors(status: Bool) {
    let image = status
      ? DSKitAsset.Image.Component.checkCirSelect.image
      : DSKitAsset.Image.Component.checkCir.image

    if status {
      backgroundColor = DSKitAsset.Color.payment.color
    } else {
      backgroundColor = DSKitAsset.Color.neutral600.color
    }

    if #available(iOS 15.0, *) {
      var configuration = configuration ?? UIButton.Configuration.plain()
      configuration.image = image
      configuration.baseForegroundColor = DSKitAsset.Color.neutral50.color
      self.configuration = configuration
    } else {
      setImage(image, for: .normal)
    }
  }
}

extension Reactive where Base: TFCheckButton {
  var buttonStatus: Binder<Bool> {
    return Binder(base.self) { btn, status in
      btn.updateColors(status: status)
    }
  }
}
