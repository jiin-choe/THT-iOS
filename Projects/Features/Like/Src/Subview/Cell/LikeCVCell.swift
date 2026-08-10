//
//  HeartListCell.swift
//  Falling
//
//  Created by Kanghos on 2023/08/10.
//

import UIKit

import Core
import DSKit
import LikeInterface
import Domain

final class LikeCVCell: TFBaseCollectionViewCell {

  private lazy var profileImageView: UIImageView = {
    let imageView = UIImageView()
    imageView.layer.cornerRadius = 10
    imageView.clipsToBounds = true
    imageView.contentMode = .scaleAspectFit
    imageView.backgroundColor = DSKitAsset.Color.neutral500.color
    imageView.tintColor = DSKitAsset.Color.neutral300.color
    imageView.image = UIImage(systemName: "person.crop.square.fill")
    return imageView
  }()

  private lazy var photoGuard = PrivateViewPhotoGuard(
    imageView: profileImageView,
    style: .compact
  )

  private let nickNameLabel: UILabel = {
    let label = UILabel()
    label.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: UIFont.thtSubTitle2M)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 1
    label.textColor = DSKitAsset.Color.neutral50.color
    return label
  }()

  private lazy var locationIconImageView: UIImageView = {
    let imageView = UIImageView()
    imageView.image = DSKitAsset.Image.Icons.pinSmall.image.withTintColor(DSKitAsset.Color.neutral400.color, renderingMode: .alwaysOriginal)
    imageView.contentMode = .scaleAspectFit
    return imageView
  }()

  private let locationLabel: UILabel = {
    let label = UILabel()
    label.font = UIFontMetrics(forTextStyle: .subheadline).scaledFont(for: UIFont.thtP2R)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 1
    label.textColor = DSKitAsset.Color.neutral400.color

    return label
  }()

  private let topicLabel: UILabel = {
    let label = UILabel()
    label.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(for: UIFont.thtCaption1R)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 1
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private lazy var chatButton = UIButton.makeCapsuleButton(type: .chat)
  private lazy var nextTimeButton = UIButton.makeCapsuleButton(type: .disLike)

  private lazy var stackView: UIStackView = {
    let stackView = UIStackView()
    stackView.axis = .horizontal
    stackView.alignment = .fill
    stackView.distribution = .fillEqually
    stackView.spacing = 16
    return stackView
  }()

  private var usesAccessibilityLayout: Bool {
    traitCollection.preferredContentSizeCategory.isAccessibilityCategory
  }

  private let newArriavalView: UIView = {
    let view = UIView()
    view.backgroundColor = DSKitAsset.Color.error.color
    view.layer.cornerRadius = 3
    view.clipsToBounds = true
    return view
  }()

  private let activityIndicator: UIActivityIndicatorView = {
    let indicator = UIActivityIndicatorView(style: .medium)
    indicator.color = DSKitAsset.Color.primary500.color
    indicator.hidesWhenStopped = true
    return indicator
  }()


  override func makeUI() {
		_ = photoGuard
		self.backgroundView = UIView().then {
			$0.backgroundColor = DSKitAsset.Color.neutral700.color
		}

    self.contentView.backgroundColor = DSKitAsset.Color.neutral600.color
    self.contentView.layer.cornerRadius = 12

		contentView.addSubviews(
			profileImageView,
			nickNameLabel,
			locationIconImageView,
			locationLabel,
      topicLabel,
			newArriavalView,
			stackView,
      activityIndicator
		)

    stackView.addArrangedSubview(nextTimeButton)
    stackView.addArrangedSubview(chatButton)

    [nextTimeButton, chatButton].forEach {
      $0.titleLabel?.numberOfLines = 2
      $0.titleLabel?.textAlignment = .center
      $0.titleLabel?.lineBreakMode = .byWordWrapping
    }

    updateResponsiveLayout()

    locationLabel.snp.makeConstraints {
      $0.centerY.equalTo(locationIconImageView)
      $0.leading.equalTo(locationIconImageView.snp.trailing)
      $0.trailing.lessThanOrEqualToSuperview().inset(12)
    }

    topicLabel.snp.makeConstraints {
      $0.top.equalTo(locationIconImageView.snp.bottom).offset(4)
      $0.leading.equalTo(nickNameLabel)
      $0.trailing.equalToSuperview().inset(12)
    }

    newArriavalView.snp.makeConstraints {
      $0.top.equalTo(profileImageView)
      $0.trailing.equalToSuperview().inset(12)
      $0.size.equalTo(6)
    }

    activityIndicator.snp.makeConstraints {
      $0.center.equalTo(stackView)
    }

    registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) {
      (cell: Self, _: UITraitCollection) in
      cell.updateResponsiveLayout()
    }
  }

  private func updateResponsiveLayout() {
    stackView.axis = usesAccessibilityLayout ? .vertical : .horizontal
    stackView.spacing = usesAccessibilityLayout ? 8 : 16

    profileImageView.snp.remakeConstraints {
      $0.width.equalTo((UIScreen.main.bounds.width - 14 * 2) * 84 / 358)
      $0.top.leading.equalToSuperview().inset(12)
      if usesAccessibilityLayout {
        $0.height.equalTo(132)
      } else {
        $0.bottom.equalToSuperview().inset(12)
      }
    }

    nickNameLabel.snp.remakeConstraints {
      $0.top.equalTo(profileImageView)
      $0.leading.equalTo(profileImageView.snp.trailing).offset(14)
      $0.trailing.lessThanOrEqualToSuperview().inset(24)
    }

    locationIconImageView.snp.remakeConstraints {
      $0.leading.equalTo(nickNameLabel)
      $0.top.equalTo(nickNameLabel.snp.bottom).offset(3)
    }

    stackView.snp.remakeConstraints {
      $0.top.equalTo(topicLabel.snp.bottom).offset(10)
      $0.leading.equalTo(nickNameLabel)
      $0.trailing.equalToSuperview().offset(-12)
      let height = usesAccessibilityLayout
        ? CGFloat(132)
        : (UIScreen.main.bounds.width - 14 * 2) * 33 / 358
      $0.height.equalTo(height)
      $0.bottom.equalToSuperview().offset(-12)
    }
  }

  override func prepareForReuse() {
    profileImageView.image = UIImage(systemName: "person.crop.square.fill")
    nickNameLabel.text = nil
    locationLabel.text = nil
    topicLabel.text = nil
    profileImageView.accessibilityLabel = nil
    photoGuard.reset()
    setPending(false, showsProgress: false)
    super.prepareForReuse()
  }

  func bind<O>(_ observer: O, like: Like) where O: ObserverType, O.Element == ( LikeCellButtonAction) {
//    profileImageView.kf.setImage(with: URL(string: like.profileURL)!)
    photoGuard.reset()
    nickNameLabel.text = like.username
    locationLabel.text = like.address
    topicLabel.text = like.topic.isEmpty ? "받은 좋아요" : "주제: \(like.topic)"
    newArriavalView.isHidden = !like.isNew
    newArriavalView.setNeedsDisplay()
    profileImageView.isAccessibilityElement = true
    profileImageView.accessibilityTraits = .button
    profileImageView.accessibilityLabel = "\(like.username), \(like.age)세, \(like.address), \(topicLabel.text ?? ""). 프로필 보기"
    chatButton.accessibilityLabel = "\(like.username)님 좋아요 수락하고 대화 시작"
    nextTimeButton.accessibilityLabel = "\(like.username)님 관심 없음"

    nextTimeButton.rx.tap
      .map { LikeCellButtonAction.reject(like) }
      .bind(to: observer)
      .disposed(by: disposeBag)

    chatButton.rx.tap
      .map { LikeCellButtonAction.chat(like) }
      .bind(to: observer)
      .disposed(by: disposeBag)

    profileImageView.rx.tapGesture()
      .when(.recognized).mapToVoid()
      .map { LikeCellButtonAction.profile(like) }
      .bind(to: observer)
      .disposed(by: disposeBag)

  }

  func setPending(_ isLocked: Bool, showsProgress: Bool) {
    chatButton.isEnabled = !isLocked
    nextTimeButton.isEnabled = !isLocked
    profileImageView.isUserInteractionEnabled = !isLocked
    stackView.alpha = isLocked ? 0.28 : 1
    accessibilityValue = showsProgress
      ? "처리 중"
      : (isLocked ? "다른 요청 처리 중" : nil)
    if showsProgress {
      activityIndicator.startAnimating()
    } else {
      activityIndicator.stopAnimating()
    }
  }
}
