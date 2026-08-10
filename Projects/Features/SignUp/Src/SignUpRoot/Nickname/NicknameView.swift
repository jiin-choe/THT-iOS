//
//  NicknameView.swift
//  SignUpInterface
//
//  Created by Kanghos on 2023/12/12.
//

import UIKit

import DSKit

final class NicknameView: TFBaseView {

  // 리디자인: 상단 진행바 (현재 가입 경로의 진행 정도 표시)
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.nickname)

  func setProgress(_ progress: CGFloat) {
    progressBar.progress = progress
  }

  lazy var titleLabel = UILabel.setTargetBold(text: "닉네임을 알려주세요.", target: "닉네임", font: .thtH1B, targetFont: .thtH1B)

  // 리디자인: 밑줄 인풋 → 채워진(filled) 라운드 인풋
  lazy var nicknameInputField = TFFilledField(
    placeholder: "닉네임",
    description: "폴링에서 활동할 자유로운 호칭을 설정해주세요",
    maxLength: 12
  )

  // 리디자인: 구석의 작은 화살표 → 하단 고정 풀폭 CTA
  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressBar,
      titleLabel,
      nicknameInputField,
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

    nicknameInputField.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(keyboardLayoutGuide.snp.top).offset(-16.adjustedH)
    }
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct NicknameViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return NicknameView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
