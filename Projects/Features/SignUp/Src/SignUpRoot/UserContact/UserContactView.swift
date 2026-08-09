//
//  UserContactView.swift
//  SignUpInterface
//
//  Created by kangho lee on 5/2/24.
//

import UIKit

import DSKit

final class UserContactView: TFBaseView {
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.hideFriends)

  lazy var titleLabel = UILabel().then {
    $0.text = "혹시 폴링에서\n아는 사람을 만날까봐\n걱정되시나요?"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtH2B
    $0.numberOfLines = 0
  }
  
  lazy var descLabel = UILabel().then {
    $0.text = "연락처는 아는 사람 차단에만 사용돼요.\n상대에게 내 연락처가 공개되지 않고, 나중에 설정에서 다시 켤 수 있어요."
    $0.font = .thtSubTitle1R
    $0.textColor = DSKitAsset.Color.neutral400.color
    $0.textAlignment = .left
    $0.numberOfLines = 0
  }
  
  lazy var blockBtn = CTAButton(btnTitle: "아는 사람 만나지 않기", initialStatus: true)
  lazy var layterBtn = CTAButton(btnTitle: "나중에 하기", initialStatus: false).then {
    $0.style = .init(
      activeTitleColor: DSKitAsset.Color.neutral400.color,
      activeBackgroundColor: DSKitAsset.Color.neutral600.color,
      inactiveTitleColor: DSKitAsset.Color.neutral400.color,
      inactiveBackgroundColor: DSKitAsset.Color.neutral600.color
    )
  }

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressBar,
      titleLabel,
      descLabel,
      blockBtn,
      layterBtn
    )

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }
    
    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(96.adjustedH)
      $0.leading.equalToSuperview().inset(38.adjusted)
    }
    
    descLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(20)
      $0.leading.trailing.equalTo(titleLabel)
    }
    
    blockBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.bottom.equalTo(layterBtn.snp.top).offset(-16)
      $0.height.equalTo(54.adjustedH)
    }
    
    layterBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.bottom.equalToSuperview().offset(-60)
      $0.height.equalTo(54.adjustedH)
    }
  }
}
#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct InputViewPreview: PreviewProvider {
  
  static var previews: some SwiftUI.View {
    UIViewPreview {
      let component = UserContactView()
      return component
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
