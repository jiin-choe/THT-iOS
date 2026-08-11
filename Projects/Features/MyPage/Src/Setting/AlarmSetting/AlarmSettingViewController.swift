//
//  AlarmSettingViewController.swift
//  MyPage
//
//  Created by Kanghos on 6/14/24.
//

import Core
import Domain
import DSKit
import RxCocoa
import UIKit

public class SettingBaseViewController: TFBaseViewController {
  public override func navigationSetting() {
    super.navigationSetting()
    navigationController?.setNavigationBarHidden(false, animated: true)
  }
}

final class AlarmSettingViewController: SettingBaseViewController {
  private let mainView = AlarmSettingView()
  private let viewModel: AlarmSettingViewModel
  private let toggle = PublishRelay<ServiceAlarmType>()
  private let permissionFetch: SystemNotificationPermissionClient.Fetch
  private let permissionAction: SystemNotificationPermissionClient.Perform
  private var items: [AlarmSettingCellViewModel] = []
  private var isSaving = false
  private var permissionState = SystemNotificationPermissionState.checking

  init(
    viewModel: AlarmSettingViewModel,
    permissionFetch: @escaping SystemNotificationPermissionClient.Fetch =
      SystemNotificationPermissionClient.fetch,
    permissionAction: @escaping SystemNotificationPermissionClient.Perform =
      SystemNotificationPermissionClient.perform
  ) {
    self.viewModel = viewModel
    self.permissionFetch = permissionFetch
    self.permissionAction = permissionAction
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
    title = "알림 설정"
  }

  override func bindViewModel() {
    mainView.tableView.dataSource = self
    mainView.tableView.delegate = self

    let output = viewModel.transform(input: .init(
      initialTrigger: .just(()),
      retryTrigger: mainView.retryButton.rx.tap.asSignal(),
      toggle: toggle.asSignal(),
      saveTrigger: mainView.saveButton.rx.tap.asSignal()
    ))

    output.items
      .drive(with: self) { owner, items in
        owner.items = items
        owner.mainView.tableView.reloadData()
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
        owner.isSaving = isSaving
        owner.mainView.setSaving(isSaving)
        owner.mainView.tableView.visibleCells
          .compactMap { $0 as? AlarmSettingCell }
          .forEach { $0.setInteractionEnabled(isSaving == false) }
      }
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)

    NotificationCenter.default.rx.notification(.pushNotificationPermissionChanged)
      .subscribe(with: self) { owner, _ in owner.refreshPermissionState() }
      .disposed(by: disposeBag)

    NotificationCenter.default.rx.notification(UIApplication.didBecomeActiveNotification)
      .subscribe(with: self) { owner, _ in owner.refreshPermissionState() }
      .disposed(by: disposeBag)

    refreshPermissionState()
  }

  private func refreshPermissionState() {
    permissionFetch { [weak self] state in
      guard let self else { return }
      permissionState = state
      guard mainView.tableView.numberOfSections > 0 else { return }
      mainView.tableView.reloadSections(IndexSet(integer: 0), with: .none)
    }
  }
}

extension AlarmSettingViewController: UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int { 2 }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    section == 0 ? 1 : items.count
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    if indexPath.section == 0 {
      guard let cell = tableView.dequeueReusableCell(
        withIdentifier: SystemNotificationPermissionCell.reuseIdentifier,
        for: indexPath
      ) as? SystemNotificationPermissionCell else {
        return tableView.dequeueFallbackCell()
      }
      cell.configure(state: permissionState) { [weak self] in
        guard let self else { return }
        permissionAction(permissionState)
      }
      return cell
    }

    guard
      items.indices.contains(indexPath.row),
      let cell = tableView.dequeueReusableCell(
        withIdentifier: AlarmSettingCell.reuseIdentifier,
        for: indexPath
      ) as? AlarmSettingCell
    else {
      return tableView.dequeueFallbackCell()
    }

    cell.configure(
      items[indexPath.row],
      isInteractionEnabled: isSaving == false,
      onToggle: { [weak self] type in self?.toggle.accept(type) }
    )
    return cell
  }
}

extension AlarmSettingViewController: UITableViewDelegate {
  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    guard indexPath.section == 1 else { return }
    guard isSaving == false, items.indices.contains(indexPath.row) else { return }
    toggle.accept(items[indexPath.row].type)
  }

  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    section == 0 ? "기기 알림 권한" : "서비스 알림"
  }

  func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
    guard section == 1 else { return nil }
    return "서비스 알림만 설정합니다. 선택적 마케팅 정보 수신 동의는 이 화면에서 변경되지 않아요."
  }
}
