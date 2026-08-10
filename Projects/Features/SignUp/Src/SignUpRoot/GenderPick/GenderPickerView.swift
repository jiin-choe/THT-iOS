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

class GenderPickerView: TFBaseView {

  lazy var genderPickerView = ButtonPickerView(
    title: "성별, 생일을 입력해주세요.", targetString: "성별, 생일",
    option1: "여자", option2: "남자"
  )
  
  lazy var birthdayLabel: UILabel = UILabel().then {
    $0.textAlignment = .left
    $0.font = .thtH2B
    $0.textColor = DSKitAsset.Color.neutral400.color
  }

  lazy var descriptionView = TFOneLineDescriptionView(description: "입력하신 나이와 성별은 추후 변경할 수 없습니다.")

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.gender)

  func setProgress(_ progress: CGFloat) {
    progressBar.progress = progress
  }

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    addSubviews(
      progressBar,
      genderPickerView,
      birthdayLabel,
      descriptionView,
      nextBtn
    )

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    genderPickerView.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(40.adjustedH)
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
