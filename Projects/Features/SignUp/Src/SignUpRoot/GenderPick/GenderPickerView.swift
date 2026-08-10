//
//  GenderPickerView.swift
//  SignUpInterface
//
//  Created by Kanghos on 2024/04/16.
//

import UIKit

import DSKit
import RxSwift
import SignUpInterface
import Domain

enum SignupIdentityDisclosureCopy {
  static let message = "추천 기준과 성인 여부 확인에 사용해요. 선택한 성별과 나이는 프로필에 표시되지만, 생년월일은 공개하지 않아요. 가입 후 직접 변경할 수 없어 수정이 필요하면 고객센터에 문의해주세요."
}

class GenderPickerView: TFBaseView {

  lazy var genderPickerView = ButtonPickerView(
    title: "성별과 생년월일을 알려주세요.", targetString: "성별과 생년월일",
    option1: "여자", option2: "남자"
  )
  
  lazy var birthdayLabel: UILabel = UILabel().then {
    $0.textAlignment = .left
    $0.font = .thtH2B
    $0.textColor = DSKitAsset.Color.neutral400.color
  }

  lazy var descriptionView = TFMultiLineDescriptionView(
    description: SignupIdentityDisclosureCopy.message
  )

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA
  private lazy var progressHeader = SignUpProgressHeader(progress: SignUpProgressStep.gender)

  func setProgress(
    _ progress: CGFloat,
    requiredStep: ShortSignUpProgressStep?,
    showsResumeNotice: Bool
  ) {
    progressHeader.progress = progress
    progressHeader.setRequiredStep(requiredStep, resumed: showsResumeNotice)
  }

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    addSubviews(
      progressHeader,
      genderPickerView,
      birthdayLabel,
      descriptionView,
      nextBtn
    )

    progressHeader.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    genderPickerView.snp.makeConstraints {
      $0.top.equalTo(progressHeader.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjustedH)
    }

    birthdayLabel.snp.makeConstraints {
      $0.leading.trailing.equalTo(genderPickerView)
      $0.top.equalTo(genderPickerView.snp.bottom).offset(64.adjustedH)
      $0.height.lessThanOrEqualTo(50)
    }

    descriptionView.snp.makeConstraints {
      $0.leading.trailing.equalTo(genderPickerView)
      $0.top.equalTo(birthdayLabel.snp.bottom).offset(16.adjustedH)
      $0.bottom.lessThanOrEqualTo(nextBtn.snp.top).offset(-16.adjustedH)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(genderPickerView)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }
  }
}

extension Reactive where Base: GenderPickerView {
  var selectedGender: Binder<Gender> {
    return Binder(base.self) { view, gender in
      view.genderPickerView.handleSelectedState(gender == .female ? .left : .right)
    }
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct GenderPickerViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return GenderPickerView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
