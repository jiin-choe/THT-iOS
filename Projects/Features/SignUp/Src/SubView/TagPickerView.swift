//
//  InterestPickerView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/21.
//

import UIKit
import SignUpInterface

import DSKit

public struct AttributedTitleInfo {
  public let title: String
  public let targetText: String

  public init(title: String, targetText: String) {
    self.title = title
    self.targetText = targetText
  }
}

final class TagPickerView: TFBaseView {

  private let titleInfo: AttributedTitleInfo
  private let subTitleInfo: AttributedTitleInfo
  private let progress: CGFloat

  init(titleInfo: AttributedTitleInfo, subTitleInfo: AttributedTitleInfo, progress: CGFloat = SignUpProgressStep.interest) {
    self.titleInfo = titleInfo
    self.subTitleInfo = subTitleInfo
    self.progress = progress
    super.init(frame: .zero)
  }

  lazy var titleLabel = UILabel.setTargetBold(text: self.titleInfo.title, target: self.titleInfo.targetText, font: .thtH1B, targetFont: .thtH1B)

  lazy var subTitleLabel = UILabel.setTargetBold(text: self.subTitleInfo.title, target: self.subTitleInfo.targetText, font: .thtH4B, targetFont: .thtH4B)

  lazy var collectionView = TagPickerCollectionView()

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA
  private lazy var progressBar = SignUpProgressBar(progress: progress)

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressBar,
      titleLabel,
      subTitleLabel,
      collectionView,
      nextBtn
    )

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(36.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    subTitleLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(20)
      $0.leading.trailing.equalTo(titleLabel)
    }

    collectionView.setContentHuggingPriority(.defaultLow, for: .vertical)
    collectionView.snp.makeConstraints {
      $0.top.equalTo(subTitleLabel.snp.bottom).offset(24)
      $0.leading.trailing.equalTo(titleLabel)
      $0.bottom.equalTo(nextBtn.snp.top).offset(-16.adjustedH)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }

    // TagPickerCollectionView가 상위뷰에 얹는 페이드 그라디언트가 CTA를 덮지 않도록 앞으로
    nextBtn.layer.zPosition = 10
    progressBar.layer.zPosition = 10
  }
}
