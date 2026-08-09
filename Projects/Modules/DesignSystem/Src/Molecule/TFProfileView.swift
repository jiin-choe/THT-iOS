//
//  TFProfileView.swift
//  DSKit
//
//  Created by Kanghos on 1/28/25.
//

import UIKit
import Core

open class TFProfileView: TFBaseView {

  public var sections = [ProfileDetailSection]()
  public var reportTap: (() -> Void)?

  public private(set) lazy var topicBarView = TFTopicBarView()

  public private(set) lazy var profileCollectionView: UICollectionView = .createProfileCollectionView()

  public override func makeUI() {
    self.profileCollectionView.dataSource = self

    self.backgroundColor = .clear
    [topicBarView, profileCollectionView].forEach {
      self.addSubview($0)
    }

    topicBarView.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(10)
      $0.top.equalToSuperview().offset(100)
    }
    profileCollectionView.snp.makeConstraints {
      $0.top.equalTo(topicBarView.snp.bottom).offset(10)
      $0.bottom.equalToSuperview().inset(100)
      $0.leading.trailing.equalTo(topicBarView)
    }
  }
}

extension TFProfileView: UICollectionViewDataSource {
  public func numberOfSections(in collectionView: UICollectionView) -> Int {
    sections.count
  }

  public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    guard sections.indices.contains(section) else { return 0 }
    return sections[section].count
  }

  public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard sections.indices.contains(indexPath.section) else { return collectionView.dequeueFallbackCell(for: indexPath) }

    switch sections[indexPath.section] {
    case let .photo(items):
      guard items.indices.contains(indexPath.item) else { return collectionView.dequeueFallbackCell(for: indexPath) }
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: ProfileCollectionViewCell.reuseIdentifier,
        for: indexPath
      ) as? ProfileCollectionViewCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      cell.bind(imageURL: items[indexPath.item].url)
      return cell
    case let .emoji(_, items, _):
      guard items.indices.contains(indexPath.item) else { return collectionView.dequeueFallbackCell(for: indexPath) }
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: TagCollectionViewCell.reuseIdentifier,
        for: indexPath
      ) as? TagCollectionViewCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      let tag = items[indexPath.item]
      cell.bind(TagItemViewModel(emojiCode: tag.emojiCode, title: tag.name))
      return cell
    case let .blocks(items):
      guard items.indices.contains(indexPath.item) else { return collectionView.dequeueFallbackCell(for: indexPath) }
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: InfoCVCell.reuseIdentifier,
        for: indexPath
      ) as? InfoCVCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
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
    }
  }

  public func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
    guard sections.indices.contains(indexPath.section) else {
      return collectionView.dequeueFallbackReusableView(ofKind: kind, for: indexPath)
    }

    if
      indexPath.section == 1,
      case let .emoji(sectionName, _, title) = sections[indexPath.section] {
      guard let header = collectionView.dequeueReusableSupplementaryView(
        ofKind: kind,
        withReuseIdentifier: ProfileInfoReusableView.reuseIdentifier,
        for: indexPath
      ) as? ProfileInfoReusableView else {
        return collectionView.dequeueFallbackReusableView(ofKind: kind, for: indexPath)
      }

      header.reportButton.rx.tap.asSignal()
        .emit(with: self, onNext: { owner, _ in
          owner.reportTap?()
        })
        .disposed(by: header.disposeBag)

      header.bind(title: title?.0, subtitle: title?.1, header: sectionName)
      return header
    }
    guard let header = collectionView.dequeueReusableSupplementaryView(
      ofKind: kind,
      withReuseIdentifier: TFCollectionReusableView.reuseIdentifier,
      for: indexPath
    ) as? TFCollectionReusableView else {
      return collectionView.dequeueFallbackReusableView(ofKind: kind, for: indexPath)
    }
    header.title = self.sections[indexPath.section].sectionTitle
    return header
  }
}

extension Reactive where Base: TFProfileView {
  public var sections: Binder<[ProfileDetailSection]> {

    return Binder(base) { base, value in
      base.sections = value
    }
  }

  public var topicBar: Binder<TopicViewModel> {
    Binder(self.base) { base, value in
      base.topicBarView.bind(value)
    }
  }
}
