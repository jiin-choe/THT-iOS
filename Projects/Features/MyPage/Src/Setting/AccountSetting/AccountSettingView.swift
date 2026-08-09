//
//  AccountSettingView.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/13/24.
//

import UIKit

import DSKit

final class AccountSettingView<CellType: MyPageDefaultTableViewCell>: MyPageDefaultTableView<CellType> {

  var deactivateBtn = TFTextButton(title: "계정 탈퇴하기")

  private let deactivateGuideStack = UIStackView().then {
    $0.axis = .vertical
    $0.alignment = .center
    $0.spacing = 6.adjustedH
  }

  private let deactivateTitleLabel = UILabel().then {
    $0.text = "잠깐, 탈퇴 전에 확인해주세요"
    $0.font = .thtP2Sb
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.textAlignment = .center
  }

  private let deactivateDescriptionLabel = UILabel().then {
    $0.text = "탈퇴하면 프로필, 대화, 매칭 기록이 삭제되며 복구할 수 없어요."
    $0.font = .thtCaption1R
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.textAlignment = .center
    $0.numberOfLines = 2
  }

  override func makeUI() {
    super.makeUI()

    self.addSubviews(deactivateGuideStack, deactivateBtn)
    deactivateGuideStack.addArrangedSubviews([deactivateTitleLabel, deactivateDescriptionLabel])

    tableView.snp.remakeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(deactivateGuideStack.snp.top).offset(-16.adjustedH)
    }

    deactivateGuideStack.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(24.adjusted)
      $0.bottom.equalTo(deactivateBtn.snp.top).offset(-10.adjustedH)
    }

    deactivateBtn.snp.makeConstraints {
      $0.centerX.equalToSuperview()
      $0.height.equalTo(50)
      $0.bottom.equalToSuperview().offset(-30)
    }
  }
}
