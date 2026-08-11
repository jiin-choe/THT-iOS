//
//  UserContactSettingView.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/10/24.
//

import UIKit

import DSKit

final class UserContactSettingView: TFBaseView {

  var tableView: UITableView!

  override func makeUI() {
    tableView = UITableView(frame: .zero, style: .insetGrouped)
    tableView.showsVerticalScrollIndicator = false
    tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    tableView.backgroundColor = DSKitAsset.Color.neutral700.color
    tableView.separatorColor = DSKitAsset.Color.neutral500.color
    tableView.rowHeight = UITableView.automaticDimension
    tableView.estimatedRowHeight = 72
    tableView.sectionHeaderTopPadding = 12
    tableView.overrideUserInterfaceStyle = .dark

    self.addSubview(tableView)
    backgroundColor = DSKitAsset.Color.neutral700.color

    tableView.snp.makeConstraints {
      $0.edges.equalTo(safeAreaLayoutGuide)
    }
  }
}
