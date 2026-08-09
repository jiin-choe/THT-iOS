//
//  SafetyCenterViewController.swift
//  MyPage
//
//  Created by Codex on 2026/08/01.
//

import UIKit

import Core
import DSKit

final class SafetyCenterViewController: TFBaseViewController {
  private let analytics: ProductAnalytics
  private let mainView = SafetyCenterView()
  var onContactBlockTap: (() -> Void)?
  var onSupportTap: (() -> Void)?

  init(analytics: ProductAnalytics) {
    self.analytics = analytics
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    view = mainView
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    analytics.track(.safetyCenterViewed(source: "settings"))
  }

  override var backButton: UIButton {
    mainView.headerView.backButton
  }

  override func bindViewModel() {
    mainView.contactBlockButton.rx.tap
      .bind(with: self) { owner, _ in
        owner.onContactBlockTap?()
      }
      .disposed(by: disposeBag)

    mainView.supportButton.rx.tap
      .bind(with: self) { owner, _ in
        owner.onSupportTap?()
      }
      .disposed(by: disposeBag)
  }

  override func navigationSetting() { }
}
