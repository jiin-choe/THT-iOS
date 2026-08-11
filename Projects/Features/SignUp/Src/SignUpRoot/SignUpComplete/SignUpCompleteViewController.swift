//
//  SignUpCompleteViewController.swift
//  SignUpInterface
//
//  Created by Kanghos on 5/28/24.
//

import UIKit
import DSKit

final class SignUpCompleteViewController: TFBaseViewController {
  typealias ViewModel = SignUpCompleteViewModel

  private let mainView = SignUpCompleteView()
  private let viewModel: ViewModel

  init(viewModel: ViewModel) {
    self.viewModel = viewModel
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    self.view = mainView
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    navigationItem.hidesBackButton = true
    navigationController?.interactivePopGestureRecognizer?.isEnabled = false
  }
  
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    
    mainView.startAnimation()
#if DEBUG
    if UserDefaults.standard.bool(forKey: "signupCompleteScrollToBottom") {
      DispatchQueue.main.async { [weak self] in
        self?.mainView.scrollToBottom()
      }
    }
#endif
  }

  override func bindViewModel() {
    let input = ViewModel.Input(
      nextBtnTap: mainView.nextBtn.rx.tap.asDriver()
    )

    let output = viewModel.transform(input: input)

    output.profileImage
      .compactMap { $0 }
      .drive(with: self, onNext: { owner, data in
        guard let image = UIImage(data: data) else { return }
        owner.mainView.setProfileImage(image)
      })
      .disposed(by: disposeBag)
  }
}
