//
//  NicknameView.swift
//  SignUpInterface
//
//  Created by Kanghos on 2023/12/12.
//

import UIKit

import DSKit

enum SignupNicknameDisclosureCopy {
  static let message = "다른 회원에게 프로필과 대화에서 보이는 이름이에요. 나중에 설정에서 변경할 수 있어요."
}

final class NicknameView: TFBaseView {

  // 리디자인: 상단 진행바 (현재 가입 경로의 진행 정도 표시)
  private lazy var progressHeader = SignUpProgressHeader(progress: SignUpProgressStep.nickname)

  func setProgress(
    _ progress: CGFloat,
    requiredStep: ShortSignUpProgressStep?,
    showsResumeNotice: Bool
  ) {
    progressHeader.progress = progress
    progressHeader.setRequiredStep(requiredStep, resumed: showsResumeNotice)
  }

  lazy var titleLabel = UILabel.setTargetBold(text: "닉네임을 알려주세요.", target: "닉네임", font: .thtH1B, targetFont: .thtH1B)

  // 리디자인: 밑줄 인풋 → 채워진(filled) 라운드 인풋
  lazy var nicknameInputField = TFFilledField(
    placeholder: "닉네임",
    maxLength: 12
  )

  private lazy var disclosureView = TFMultiLineDescriptionView(
    description: SignupNicknameDisclosureCopy.message
  )

  // 리디자인: 구석의 작은 화살표 → 하단 고정 풀폭 CTA
  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressHeader,
      titleLabel,
      nicknameInputField,
      disclosureView,
      nextBtn
    )

    progressHeader.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressHeader.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    nicknameInputField.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    disclosureView.snp.makeConstraints {
      $0.top.equalTo(nicknameInputField.snp.bottom).offset(12.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
      $0.bottom.lessThanOrEqualTo(nextBtn.snp.top).offset(-16.adjustedH)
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
