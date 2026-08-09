//
//  UserInfoView.swift
//  Falling
//
//  Created by Kanghos on 2023/10/09.
//

import UIKit

import Core
import DSKit
import Domain

final class UserInfoView: TFBaseView {
  public var sections: [ProfileDetailSection] = [] {
    didSet {
      let infoSections = sections.filter { section in
        if case .photo = section { return false }
        return true
      }
      if infoSections.count != sections.count {
        sections = infoSections
        return
      }
      collectionView.reloadData()
    }
  }
  public var reportTap: (() -> Void)?
  public var reportButton = UIButton.createReportButton()
  public private(set) lazy var visualEffectView: UIVisualEffectView = {
    let visualView = UIVisualEffectView(effect: UIBlurEffect(style: .regular))
    return visualView
  }()

  lazy var collectionView: UICollectionView = .createCardUserCollectionView()

  enum Metric {
    static let horizontalPadding: CGFloat = 12.f
    static let verticalPadding: CGFloat = 12.f
  }

  override func makeUI() {
    self.collectionView.dataSource = self
    self.collectionView.isScrollEnabled = false
    self.collectionView.backgroundColor = .clear
    self.collectionView.accessibilityLabel = "프로필 상세 정보"
    self.reportButton.accessibilityLabel = "신고 또는 차단"
    self.reportButton.accessibilityHint = "이 무디를 신고하거나 차단하는 메뉴를 엽니다."
    self.reportButton.accessibilityTraits = .button

    self.backgroundColor = .clear
    addSubviews(visualEffectView, collectionView, reportButton)

    visualEffectView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    collectionView.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(Metric.horizontalPadding)
      $0.top.bottom.equalToSuperview().inset(Metric.verticalPadding)
      $0.height.greaterThanOrEqualTo(100)
    }

    reportButton.snp.makeConstraints {
      $0.top.trailing.equalToSuperview().inset(Metric.horizontalPadding)
      $0.size.equalTo(24)
    }
  }
}

extension UserInfoView: UICollectionViewDataSource {
  func numberOfSections(in collectionView: UICollectionView) -> Int {
    sections.count
  }

  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    guard sections.indices.contains(section) else { return 0 }
    return sections[section].count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard sections.indices.contains(indexPath.section) else {
      return collectionView.dequeueFallbackCell(for: indexPath)
    }
    switch sections[indexPath.section] {
    case let .emoji(_, items, _):
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: TagCollectionViewCell.reuseIdentifier,
        for: indexPath
      ) as? TagCollectionViewCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      guard items.indices.contains(indexPath.item) else { return cell }
      let tag = items[indexPath.item]
      cell.bind(TagItemViewModel(emojiCode: tag.emojiCode, title: tag.name))
      return cell
    case let .blocks(items):
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: InfoCVCell.reuseIdentifier,
        for: indexPath
      ) as? InfoCVCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      guard items.indices.contains(indexPath.item) else { return cell }
      let (title, content) = items[indexPath.item]
      cell.bind(title, content)
      return cell
    case let .text(_, content):
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: ProfileIntroduceCell.reuseIdentifier,
        for: indexPath
      ) as? ProfileIntroduceCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      cell.bind(content)
      return cell
    case .photo(_):
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: InfoCVCell.reuseIdentifier,
        for: indexPath
      ) as? InfoCVCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      return cell
    }
  }

  public func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
   
    let header = collectionView.dequeueReusableView(for: indexPath, ofKind: kind, viewType: TFCollectionReusableView.self)
    header.title = self.sections.indices.contains(indexPath.section)
      ? self.sections[indexPath.section].sectionTitle
      : nil
    return header
  }
}
