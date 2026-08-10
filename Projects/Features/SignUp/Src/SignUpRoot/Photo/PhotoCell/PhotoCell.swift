//
//  PhotoCell.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/21.
//

import UIKit

import DSKit

import RxCocoa
import RxSwift

final class PhotoCell: TFBaseCollectionViewCell {
  private var image: UIImage?

  lazy var imageView = UIImageView().then {
    $0.layer.cornerRadius = 14
    $0.contentMode = .scaleAspectFill
  }

  lazy var addButton = UIButton.plusButton.then {
    $0.isUserInteractionEnabled = false
  }

  private lazy var statusBadge = UILabel().then {
    $0.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(
      for: .thtCaption1M,
      maximumPointSize: 18
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.textAlignment = .center
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.backgroundColor = DSKitAsset.Color.neutral600.color.withAlphaComponent(0.88)
    $0.layer.cornerRadius = 11
    $0.layer.masksToBounds = true
  }

  override func makeUI() {
    contentView.addSubview(addButton)
    contentView.addSubview(imageView)
    contentView.addSubview(statusBadge)

    contentView.layer.borderColor = DSKitAsset.Color.primary500.color.cgColor
    contentView.layer.borderWidth = 2
    contentView.layer.masksToBounds = true
    contentView.layer.cornerRadius = 10

    imageView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    addButton.snp.makeConstraints {
      $0.width.equalTo(52)
      $0.height.equalTo(24)
      $0.center.equalToSuperview()
    }

    statusBadge.snp.makeConstraints {
      $0.top.leading.equalToSuperview().inset(10)
      $0.height.greaterThanOrEqualTo(22)
      $0.width.greaterThanOrEqualTo(44)
    }
  }

  func bind(_ viewModel: PhotoCellViewModel) {
    if let data = viewModel.data {
      self.imageView.image = UIImage(data: data)
    } else {
      self.imageView.image = nil
    }

    contentView.layer.borderColor = viewModel.cellType == .required
    ? DSKitAsset.Color.primary500.color.cgColor
    : DSKitAsset.Color.neutral400.color.cgColor

    statusBadge.text = viewModel.cellType == .required ? "필수" : "선택"
    statusBadge.backgroundColor = viewModel.cellType == .required
    ? DSKitAsset.Color.primary500.color.withAlphaComponent(0.92)
    : DSKitAsset.Color.neutral600.color.withAlphaComponent(0.88)
  }

  override func prepareForReuse() {
    super.prepareForReuse()

    self.imageView.image = nil
  }
}
