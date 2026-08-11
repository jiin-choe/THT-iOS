//
//  SignUpCompleteView.swift
//  SignUpInterface
//
//  Created by Kanghos on 5/28/24.
//

import UIKit

import DSKit

enum SignUpCompleteCopy {
  static let title = "가입이 완료됐어요\n오늘의 주제로 첫 추천을 시작해요"
  static let description = "필수 가입은 끝났어요. 선택 프로필은 나중에 설정에서 천천히 추가할 수 있어요."
  static let optionalTitle = "더 알려주면 도움이 될 수 있어요"
  static let optionalDescription = "관심사와 자기소개를 추가하면 공통점을 찾고 대화를 시작하는 데 도움이 될 수 있어요."
  static let optionalDisclosure = "선택 사항 · 지금 건너뛰어도 추천을 시작할 수 있어요."
  static let primaryAction = "오늘의 주제 선택하기"
}

final class SignUpCompleteView: TFBaseView {
  private let scrollView = UIScrollView()
  private let contentView = UIView()

  lazy var containerView = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral700.color
  }

  lazy var titleLabel = UILabel().then {
    $0.text = SignUpCompleteCopy.title
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = UIFontMetrics(forTextStyle: .title1).scaledFont(for: .thtH3B)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
    $0.textAlignment = .center
  }

  lazy var descLabel = UILabel().then {
    $0.text = SignUpCompleteCopy.description
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtH5R)
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
  }

  private lazy var valueStack = UIStackView().then {
    $0.axis = .vertical
    $0.spacing = 12
    $0.alignment = .fill
    $0.distribution = .fill
  }

  private lazy var topicValueRow = makeValueRow("오늘의 주제로 자연스럽게 대화를 시작해요")
  private lazy var safetyValueRow = makeValueRow("사진과 기본 정보가 있는 프로필부터 추천해요")
  private lazy var chatValueRow = makeValueRow("서로 마음이 맞으면 대화를 이어갈 수 있어요")

  private lazy var optionalStack = UIStackView().then {
    $0.axis = .vertical
    $0.spacing = 8
    $0.alignment = .fill
    $0.isLayoutMarginsRelativeArrangement = true
    $0.layoutMargins = UIEdgeInsets(top: 18, left: 18, bottom: 18, right: 18)
    $0.backgroundColor = DSKitAsset.Color.neutral600.color
    $0.layer.cornerRadius = 8
  }

  private lazy var optionalTitleLabel = UILabel().then {
    $0.text = SignUpCompleteCopy.optionalTitle
    $0.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtH5B)
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.primary500.color
    $0.numberOfLines = 0
  }

  private lazy var optionalDescriptionLabel = UILabel().then {
    $0.text = SignUpCompleteCopy.optionalDescription
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtP1R)
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.numberOfLines = 0
  }

  private lazy var optionalDisclosureLabel = UILabel().then {
    $0.text = SignUpCompleteCopy.optionalDisclosure
    $0.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: .thtCaption1M)
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral400.color
    $0.numberOfLines = 0
  }

  private lazy var gradientView = TFShimmerGradientView()

  lazy var imageView = UIImageView().then {
    $0.image = UIImage(systemName: "person.crop.circle.fill")
    $0.tintColor = DSKitAsset.Color.neutral400.color
    $0.backgroundColor = DSKitAsset.Color.neutral600.color
    $0.contentMode = .scaleAspectFit
    $0.clipsToBounds = true
    $0.layer.cornerRadius = 20
    $0.isAccessibilityElement = true
    $0.accessibilityLabel = "대표 프로필 사진 자리표시자"
  }

  lazy var nextBtn = CTAButton(btnTitle: SignUpCompleteCopy.primaryAction, initialStatus: true)

  override func makeUI() {
    addSubview(containerView)
    containerView.addSubviews(scrollView, nextBtn)
    scrollView.addSubview(contentView)
    contentView.addSubviews(titleLabel, descLabel, gradientView, imageView, valueStack, optionalStack)

    [topicValueRow, safetyValueRow, chatValueRow].forEach {
      valueStack.addArrangedSubview($0)
    }
    [optionalTitleLabel, optionalDescriptionLabel, optionalDisclosureLabel].forEach {
      optionalStack.addArrangedSubview($0)
    }

    nextBtn.titleLabel?.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtH5B)
    nextBtn.titleLabel?.adjustsFontForContentSizeCategory = true

    containerView.snp.makeConstraints { $0.edges.equalToSuperview() }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20)
      $0.bottom.equalTo(safeAreaLayoutGuide).inset(12)
      $0.height.greaterThanOrEqualTo(54)
    }

    scrollView.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(nextBtn.snp.top).offset(-12)
    }

    contentView.snp.makeConstraints {
      $0.edges.equalTo(scrollView.contentLayoutGuide)
      $0.width.equalTo(scrollView.frameLayoutGuide)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(32)
      $0.leading.trailing.equalToSuperview().inset(28)
    }

    descLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(16)
      $0.leading.trailing.equalToSuperview().inset(28)
    }

    gradientView.snp.makeConstraints {
      $0.top.equalTo(descLabel.snp.bottom).offset(24)
      $0.centerX.equalToSuperview()
      $0.size.equalTo(176)
    }

    imageView.snp.makeConstraints {
      $0.center.equalTo(gradientView)
      $0.size.equalTo(152)
    }

    valueStack.snp.makeConstraints {
      $0.top.equalTo(gradientView.snp.bottom).offset(24)
      $0.leading.trailing.equalToSuperview().inset(28)
    }

    optionalStack.snp.makeConstraints {
      $0.top.equalTo(valueStack.snp.bottom).offset(24)
      $0.leading.trailing.equalToSuperview().inset(22)
      $0.bottom.equalToSuperview().inset(24)
    }
  }

  func startAnimation() {
    gradientView.animate(frame: gradientView.bounds)
  }

  func setProfileImage(_ image: UIImage) {
    imageView.image = image
    imageView.contentMode = .scaleAspectFill
    imageView.accessibilityLabel = "선택한 대표 프로필 사진"
  }

  func scrollToBottom() {
    layoutIfNeeded()
    let maximumOffset = max(
      -scrollView.adjustedContentInset.top,
      scrollView.contentSize.height - scrollView.bounds.height + scrollView.adjustedContentInset.bottom
    )
    scrollView.setContentOffset(CGPoint(x: 0, y: maximumOffset), animated: false)
  }

  private func makeValueRow(_ text: String) -> UIView {
    let icon = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
    icon.tintColor = DSKitAsset.Color.primary500.color
    icon.contentMode = .scaleAspectFit
    icon.isAccessibilityElement = false
    icon.snp.makeConstraints { $0.size.equalTo(20) }

    let label = UILabel().then {
      $0.text = text
      $0.font = UIFontMetrics(forTextStyle: .subheadline).scaledFont(for: .thtP1R)
      $0.adjustsFontForContentSizeCategory = true
      $0.textColor = DSKitAsset.Color.neutral50.color
      $0.numberOfLines = 0
    }

    return UIStackView(arrangedSubviews: [icon, label]).then {
      $0.axis = .horizontal
      $0.spacing = 10
      $0.alignment = .top
    }
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct SignUpCompleteViewPreview: PreviewProvider {
  static var previews: some SwiftUI.View {
    UIViewPreview {
      SignUpCompleteView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
