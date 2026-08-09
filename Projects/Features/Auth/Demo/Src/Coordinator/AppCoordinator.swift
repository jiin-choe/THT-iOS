//
//  AppCoordinator.swift
//  AuthDemo
//
//  Created by Kanghos on 6/3/24.
//

import UIKit
import SignUpInterface
import AuthInterface
import Core
import DSKit

protocol AppCoordinating {
  func authFlow()
}

final class AppCoordinator: LaunchCoordinator, AppCoordinating {

  private let authBuildable: AuthBuildable

  init(
    viewControllable: ViewControllable,
    authBuildable: AuthBuildable
  ) {
    self.authBuildable = authBuildable
    super.init(viewControllable: viewControllable)
  }

  public override func start() {
    authFlow()
  }

  // MARK: - public
  func authFlow() {
    let authCoordinator = self.authBuildable.build()

    attachChild(authCoordinator)
    authCoordinator.finishFlow = { [weak self, weak authCoordinator] in
      guard let authCoordinator else { return }
      self?.detachChild(authCoordinator)
      self?.mainFlow()
    }
    authCoordinator.start()
  }

  class MainViewController: TFBaseViewController {
    override func makeUI() {
      let button = UIButton()
      button.setTitle("가입내역 지우기", for: .normal)
      button.backgroundColor = DSKitAsset.Color.primary500.color
      self.view.addSubview(button)
      button.addAction(UIAction {_ in 
        UserDefaults.standard.removeObject(forKey: "phoneNumber")
      }, for: .touchUpInside)
      button.layer.cornerRadius = 16
      button.clipsToBounds = true

      button.snp.makeConstraints {
        $0.center.equalToSuperview()
        $0.height.equalTo(60)
        $0.width.equalToSuperview().inset(80)
      }
    }
  }

  func mainFlow() {
    replaceWindowRootViewController(rootViewController: viewControllable)
    let vc = MainViewController()

    self.viewControllable.setViewControllers([vc])
  }
}
