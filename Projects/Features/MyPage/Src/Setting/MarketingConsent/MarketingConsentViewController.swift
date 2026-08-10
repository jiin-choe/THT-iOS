import DSKit
import RxCocoa
import UIKit

final class MarketingConsentViewController: SettingBaseViewController {
  private let mainView = MarketingConsentView()
  private let viewModel: MarketingConsentViewModel
  private let consentChanged = PublishRelay<Bool>()

  init(viewModel: MarketingConsentViewModel) {
    self.viewModel = viewModel
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    view = mainView
  }

  override func navigationSetting() {
    super.navigationSetting()
    title = "마케팅 정보 수신"
  }

  override func bindViewModel() {
    mainView.consentSwitch.rx.controlEvent(.valueChanged)
      .map { [weak mainView] in mainView?.consentSwitch.isOn ?? false }
      .bind(to: consentChanged)
      .disposed(by: disposeBag)

    let output = viewModel.transform(input: .init(
      initialTrigger: .just(()),
      retryTrigger: mainView.retryButton.rx.tap.asSignal(),
      consentChanged: consentChanged.asSignal(),
      documentTrigger: mainView.documentButton.rx.tap.asSignal(),
      saveTrigger: mainView.saveButton.rx.tap.asSignal()
    ))

    output.content
      .compactMap { $0 }
      .drive(with: self) { owner, content in
        owner.mainView.configure(content)
      }
      .disposed(by: disposeBag)

    output.loadState
      .drive(with: self) { owner, state in
        owner.mainView.render(state)
      }
      .disposed(by: disposeBag)

    output.isSaveEnabled
      .drive(mainView.saveButton.rx.isEnabled)
      .disposed(by: disposeBag)

    output.isSaving
      .drive(with: self) { owner, isSaving in
        owner.mainView.setSaving(isSaving)
      }
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)
  }
}
