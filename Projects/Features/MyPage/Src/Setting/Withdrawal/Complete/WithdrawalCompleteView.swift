//
//  WithdrawalCompleteView.swift
//  MyPage
//
//  Created by Kanghos on 7/4/24.
//

import UIKit

import DSKit
import SnapKit
import Then

import MyPageInterface
import Core

final class WithdrawalCompleteViewController: TFBaseViewController {
  weak var delegate: MySettingCoordinatingActionDelegate?

  private let mainView = WithdrawalCompleteView()

  override func loadView() {
    self.view = mainView
  }

  override func bindViewModel() {
    mainView.button.rx.tap
      .bind(with: self) { owner, _ in
        NotificationCenter.default.post(Notification(name: .needAuthLogout))
      }.disposed(by: disposeBag)
  }
}

private final class WithdrawalCompleteView: TFBaseView {
  let button = WhiteStrokeMediumButton(title: AccountWithdrawalCopy.completionAction)

  private let scrollView = UIScrollView().then {
    $0.showsVerticalScrollIndicator = false
    $0.alwaysBounceVertical = false
  }

  private let contentStack = UIStackView().then {
    $0.axis = .vertical
    $0.alignment = .fill
    $0.spacing = 18
  }

  private let imageView = UIImageView().then {
    $0.image = DSKitAsset.Bx.withdraw.image
    $0.contentMode = .scaleAspectFit
    $0.isAccessibilityElement = false
  }

  private let titleLabel = UILabel().then {
    $0.text = AccountWithdrawalCopy.completionTitle
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: .thtH4Sb)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
    $0.textAlignment = .center
  }

  private let descriptionLabel = UILabel().then {
    $0.text = AccountWithdrawalCopy.completionDescription
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtP1R)
    $0.adjustsFontForContentSizeCategory = true
    $0.numberOfLines = 0
    $0.textAlignment = .center
  }

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral700.color
    addSubview(scrollView)
    scrollView.addSubview(contentStack)
    contentStack.addArrangedSubviews([imageView, titleLabel, descriptionLabel, button])
    contentStack.setCustomSpacing(28, after: imageView)
    contentStack.setCustomSpacing(36, after: descriptionLabel)

    scrollView.snp.makeConstraints {
      $0.edges.equalTo(safeAreaLayoutGuide)
    }

    contentStack.snp.makeConstraints {
      $0.top.bottom.equalTo(scrollView.contentLayoutGuide).inset(32)
      $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(20)
      $0.centerY.equalTo(scrollView.frameLayoutGuide).priority(.low)
    }

    imageView.snp.makeConstraints {
      $0.height.equalTo(220)
    }

    button.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(54)
    }
  }
}
