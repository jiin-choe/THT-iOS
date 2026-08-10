//
//  PolicyAgreementView.swift
//  Falling
//
//  Created by Hoo's MacBookPro on 2023/10/02.
//

import UIKit

import DSKit
import SignUpInterface

final class PolicyAgreementView: TFBaseView {
  private lazy var logoView: UIImageView = UIImageView().then {
    $0.image = DSKitAsset.Image.Component.fallingLogo.image
    $0.contentMode = .scaleAspectFit
  }

  private lazy var titleLabel = UILabel().then {
    $0.text = "폴링을 이용하려면 동의가 필요해요."
    $0.font = .thtH5Sb
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.numberOfLines = 0
  }

  lazy var selectAllBtn = TFCheckButton(btnTitle: "필수 약관 전체 동의", initialStatus: false).then {

    $0.titleLabel?.font = .thtH5B
  }

  private(set) lazy var tableView = UITableView().then {
    $0.separatorStyle = .none
    $0.backgroundColor = .clear
    $0.register(cellType: ServiceAgreementRowView.self)
    $0.estimatedRowHeight = 110
    $0.rowHeight = UITableView.automaticDimension
    $0.allowsSelection = true
  }

  lazy var nextBtn = CTAButton(btnTitle: "시작하기", initialStatus: false)

  private lazy var discriptionText = UILabel.createMultiLineDescriptionLabel().then {
    $0.text = """
 Falling은 만 18세 이상만 이용할 수 있어요.
 본인 계정과 정확한 정보를 사용해 주세요.
"""
    $0.lineBreakMode = .byWordWrapping
  }

  // 리디자인: 상단 진행바 (필수 1단계)
  private lazy var progressHeader = SignUpProgressHeader(progress: SignUpProgressStep.policy)

  func setProgress(_ progress: CGFloat?) {
    progressHeader.isHidden = progress == nil
    if let progress {
      progressHeader.progress = progress
    }
  }

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    addSubviews([progressHeader, logoView, titleLabel, selectAllBtn, tableView, nextBtn, discriptionText])

    progressHeader.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    logoView.snp.makeConstraints {
      $0.leading.equalToSuperview().inset(28.adjusted)
      $0.top.equalToSuperview().inset(134.adjustedH)
      $0.height.equalTo(22.adjustedH)
      $0.width.equalTo(77.adjusted)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(logoView.snp.bottom).offset(52.adjustedH)
      $0.leading.equalTo(logoView)
      $0.trailing.equalToSuperview().inset(28.adjustedH)
      $0.height.greaterThanOrEqualTo(40)
    }

    tableView.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(28.adjustedH)
      $0.top.equalTo(titleLabel.snp.bottom).offset(34)
      $0.height.lessThanOrEqualTo(400).priority(.low)
      $0.bottom.equalTo(selectAllBtn.snp.top).offset(20)
    }

    selectAllBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(nextBtn)
      $0.bottom.equalTo(nextBtn.snp.top).offset(-16.adjustedH)
      $0.height.greaterThanOrEqualTo(54.adjustedH)
    }

    nextBtn.snp.makeConstraints {
      $0.bottom.equalTo(discriptionText.snp.top).offset(-6)
      $0.leading.trailing.equalToSuperview().inset(22.adjusted)
      $0.height.greaterThanOrEqualTo(54.adjustedH)
    }
    discriptionText.snp.makeConstraints {
      $0.bottom.equalToSuperview().offset(-82.adjustedH)
      $0.leading.trailing.equalTo(nextBtn)
    }
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct TFCheckButtonwPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      PolicyAgreementView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
