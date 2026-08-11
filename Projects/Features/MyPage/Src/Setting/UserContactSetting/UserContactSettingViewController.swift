//
//  UserContactSettingViewController.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/10/24.
//

import UIKit

import Core
import DSKit

final class UserContactSettingViewController: SettingBaseViewController {
  private let mainView = UserContactSettingView()
  private let viewModel: UserContactSettingViewModel?
  private let previewStatus: ContactExclusionStatus?

  static let reuseIdentifier = "cell"

  private var status: ContactExclusionStatus = .loading {
    didSet {
      DispatchQueue.main.async {
        self.mainView.tableView.reloadData()
      }
    }
  }

  init(viewModel: UserContactSettingViewModel) {
    self.viewModel = viewModel
    self.previewStatus = nil
    super.init(nibName: nil, bundle: nil)
  }

  init(previewStatus: ContactExclusionStatus) {
    self.viewModel = nil
    self.previewStatus = previewStatus
    super.init(nibName: nil, bundle: nil)
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  override func loadView() {
    self.view = mainView
  }

  override func bindViewModel() {
    mainView.tableView.dataSource = self
    mainView.tableView.delegate = self
    mainView.tableView.allowsSelection = false

    if let previewStatus {
      status = previewStatus
      return
    }

    guard let viewModel else { return }

    let input = UserContactSettingViewModel.Input(
      viewDidAppear: self.rx.viewDidAppear.asDriver().mapToVoid()
    )

    let output = viewModel.transform(input: input)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)

    output.status
      .drive(with: self) {
        $0.status = $1
      }.disposed(by: disposeBag)
  }

  override func navigationSetting() {
    super.navigationSetting()
    self.title = "연락처 제외 설정"
  }
}

// TODO: 공통 된 거 처리할 수 있는 Adapter 만들기
extension UserContactSettingViewController: UITableViewDelegate {
  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {

    let header = UIView()

    let label = UILabel().then {
      $0.text = "기존 설정"
      $0.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtP1R)
      $0.adjustsFontForContentSizeCategory = true
      $0.textColor = DSKitAsset.Color.neutral50.color
    }

    header.addSubview(label)
    label.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(16)
      $0.top.equalToSuperview().offset(20)
      $0.bottom.equalToSuperview().offset(-5)
    }

    return header
  }
}

extension UserContactSettingViewController: UITableViewDataSource {
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    1
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: Self.reuseIdentifier, for: indexPath)
    var content = cell.defaultContentConfiguration()
    cell.accessoryView = nil

    content.text = "연락처에 저장된 지인 제외"
    content.textProperties.font = .preferredFont(forTextStyle: .headline)
    content.textProperties.color = DSKitAsset.Color.neutral50.color

    content.secondaryText = ContactExclusionSafetyPolicy.make(status: status).statusText
    content.secondaryTextProperties.color = DSKitAsset.Color.neutral300.color
    content.secondaryTextProperties.font = .preferredFont(forTextStyle: .body)
    cell.contentConfiguration = content
    cell.backgroundColor = DSKitAsset.Color.neutral600.color
    cell.selectionStyle = .none
    return cell
  }

  func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {

    return ContactExclusionSafetyPolicy.make(status: status).footerText
  }
}

public enum ContactExclusionPreviewFactory {
  public static func make(step: String) -> UIViewController {
    if step == "selection" {
      return SyntheticContactSelectionPreviewViewController()
    }

    let status: ContactExclusionStatus
    switch step {
    case "loading": status = .loading
    case "unavailable": status = .unavailable
    default: status = .loaded(12)
    }
    return UserContactSettingViewController(previewStatus: status)
  }
}
