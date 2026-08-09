//
//  LocationInputView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/27.
//

import UIKit

import DSKit

final class LocationInputView: TFBaseView {
  // 리디자인: 상단 진행바 + 하단 풀폭 CTA (필수 5/7단계)
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.location)

  lazy var titleLabel = UILabel.setTargetBold(text: "현재 위치를 알려주세요.", target: "현재 위치를", font: .thtH1B, targetFont: .thtH1B)

  lazy var descriptionView = TFMultiLineDescriptionView(
    description: "근처 생활권의 추천 정확도를 높이기 위해 사용돼요.\n프로필에는 정확한 위치가 표시되지 않습니다."
  )

  lazy var locationField = LocationInputField()

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressBar,
      titleLabel,
      descriptionView,
      locationField,
      nextBtn
    )

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    descriptionView.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(16.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    locationField.snp.makeConstraints {
      $0.top.equalTo(descriptionView.snp.bottom).offset(28.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }
  }
}
#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct LocationInputViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      let component = LocationInputView()
      component.locationField.bind("서울시 성북구 성북동")
      return component
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
