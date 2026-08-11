//
//  AccountSettingView.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/13/24.
//

import UIKit

import DSKit
import MyPageInterface

final class AccountSettingView<CellType: MyPageDefaultTableViewCell>: MyPageDefaultTableView<CellType> {

  var deactivateBtn = TFTextButton(title: AccountWithdrawalCopy.overviewAction).then {
    $0.makeView(
      title: AccountWithdrawalCopy.overviewAction,
      font: .preferredFont(forTextStyle: .body),
      color: DSKitAsset.Color.neutral300.color
    )
    $0.titleLabel?.adjustsFontForContentSizeCategory = true
  }

  private let deactivateGuideStack = UIStackView().then {
    $0.axis = .vertical
    $0.alignment = .center
    $0.spacing = 6.adjustedH
  }

  private let deactivateTitleLabel = UILabel().then {
    $0.text = AccountWithdrawalCopy.overviewTitle
    $0.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtP2Sb)
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
    $0.adjustsFontForContentSizeCategory = true
  }

  private let deactivateDescriptionLabel = UILabel().then {
    $0.text = AccountWithdrawalCopy.overviewDescription
    $0.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: .thtCaption1R)
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
    $0.adjustsFontForContentSizeCategory = true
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
      $0.height.greaterThanOrEqualTo(52)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-20)
    }

    updateDecorativeImageVisibility()
  }

  override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    updateDecorativeImageVisibility()
  }

  private func updateDecorativeImageVisibility() {
    cardView.isHidden = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
  }
}
