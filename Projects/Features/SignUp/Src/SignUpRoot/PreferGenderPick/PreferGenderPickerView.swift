//
//  PreferGenderPickerView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//
import UIKit

import DSKit
import RxSwift
import SignUpInterface
import Domain

enum SignupPreferenceDisclosureCopy {
  static let message = "추천 상대 범위를 정하는 데 사용해요. 프로필에는 표시되지 않으며, 나중에 설정에서 변경할 수 있어요."
}

final class PreferGenderPickerView: TFBaseView {

  lazy var genderPickerView = TFButtonPickerView(
    title: "선호 성별을 알려주세요.", targetString: "선호 성별",
    options: GenderMapper.options
  )

  lazy var descriptionView = TFMultiLineDescriptionView(
    description: SignupPreferenceDisclosureCopy.message
  )

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA
  private lazy var progressHeader = SignUpProgressHeader(progress: SignUpProgressStep.preferGender)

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
      descriptionView,
      nextBtn
    )

    progressHeader.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    genderPickerView.snp.makeConstraints {
      $0.top.equalTo(progressHeader.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    descriptionView.snp.makeConstraints {
      $0.top.equalTo(genderPickerView.snp.bottom).offset(10)
      $0.leading.trailing.equalTo(genderPickerView)
      $0.bottom.lessThanOrEqualTo(nextBtn.snp.top).offset(-16.adjustedH)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(genderPickerView)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }
  }
}

extension Reactive where Base: PreferGenderPickerView {
  var selectedGender: Binder<Gender> {
    Binder(base.self) { view, gender in
      view.genderPickerView.handleSelectedState(GenderMapper.toOption(gender))
    }
  }
}

struct GenderMapper {
  static func toOption(_ gender: Gender) -> TFButtonPickerView.Option {
    switch gender {
    case .female:
      return .init(key: 0, value: "여자")
    case .male:
      return .init(key: 1, value: "남자")
    case .bisexual:
      return .init(key: 2, value: "모두")
    }
  }

  static func toGender(_ option: TFButtonPickerView.Option) -> Gender {
    switch option.key {
    case 0: return .female
    case 1: return .male
    default: return .bisexual
    }
  }

  static var options: [String] {
    return ["여자", "남자", "모두"]
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct PreferGenderPickerViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return PreferGenderPickerView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
