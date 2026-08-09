//
//  SignUpCompleteView.swift
//  SignUpInterface
//
//  Created by Kanghos on 5/28/24.
//

import UIKit

import DSKit

final class SignUpCompleteView: TFBaseView {
  lazy var containerView = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral700.color
  }

  lazy var titleLabel: UILabel = UILabel().then {
    $0.text = "환영해요! 💫\n첫 추천을 받을 준비가 끝났어요"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtH3B
    $0.numberOfLines = 0
    $0.textAlignment = .center
  }
  
  lazy var descLabel = UILabel().then {
    $0.text = "오늘의 주제를 고르면 지금 대화하기 좋은 프로필부터 보여드릴게요."
    $0.font = .thtH5R
    $0.textColor = DSKitAsset.Color.neutral400.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
  }

  private lazy var valueStack = UIStackView().then {
    $0.axis = .vertical
    $0.spacing = 8
    $0.alignment = .fill
    $0.distribution = .fill
  }

  private lazy var topicValueLabel = makeValueLabel("오늘의 주제로 자연스럽게 시작")
  private lazy var safetyValueLabel = makeValueLabel("사진과 기본 정보가 있는 프로필 추천")
  private lazy var chatValueLabel = makeValueLabel("서로 마음이 맞으면 바로 대화")

  private lazy var gradientView = TFShimmerGradientView()

  lazy var imageView = UIImageView().then {
    $0.contentMode = .scaleAspectFill
    $0.clipsToBounds = true
    $0.layer.cornerRadius = 20 * Metric.wRatio
  }

  lazy var nextBtn = CTAButton(btnTitle: "첫 추천 받기", initialStatus: true)
  
  private enum Metric {
    static let wRatio: CGFloat = UIScreen.main.bounds.width / 390.0
    static let hRatio: CGFloat = UIScreen.main.bounds.height / 844
  }

  override func makeUI() {
    addSubview(containerView)
    containerView.addSubviews(
      titleLabel,
      descLabel,
      gradientView,
      imageView,
      valueStack,
      nextBtn
    )

    [
      topicValueLabel,
      safetyValueLabel,
      chatValueLabel
    ].forEach { valueStack.addArrangedSubview($0) }

    containerView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(140.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(38)
    }

    descLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(20)
      $0.leading.trailing.equalToSuperview().inset(38)
    }
    gradientView.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.size.equalTo(184).multipliedBy(Metric.wRatio)
    }

    imageView.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.size.equalTo(160).multipliedBy(Metric.wRatio)
    }

    valueStack.snp.makeConstraints {
      $0.top.equalTo(imageView.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(38.adjusted)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20)
      $0.bottom.equalToSuperview().offset(-60)
      $0.height.equalTo(54)
    }

  }
  
  func startAnimation() {
    gradientView.animate(frame: gradientView.bounds)
  }

  private func makeValueLabel(_ text: String) -> UILabel {
    UILabel().then {
      $0.text = text
      $0.font = .thtCaption1M
      $0.textColor = DSKitAsset.Color.neutral300.color
      $0.textAlignment = .center
      $0.numberOfLines = 1
    }
  }
}
#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct SignUpCompleteViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      let component = SignUpCompleteView()
      component.imageView.image =  DSKitAsset.Image.DummyUser.userCard1.image

      return component
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
