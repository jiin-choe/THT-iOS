//
//  TagCollectionView.swift
//  Like
//
//  Created by Kanghos on 2023/12/20.
//

import UIKit

public final class TagCollectionView: TFBaseView {
  public lazy var sections: [ProfileInfoSection] = [] {
    didSet {
      DispatchQueue.main.async {
        self.collectionView.reloadData()
      }
    }
  }

  public lazy var collectionView: UICollectionView = {
    let layout = LeftAlignCollectionViewFlowLayout()
    layout.scrollDirection = .vertical
    layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
    layout.headerReferenceSize = CGSize(width: 200, height: 50)

    let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    collectionView.register(cellType: TagCollectionViewCell.self)
    collectionView.register(cellType: ProfileIntroduceCell.self)
    collectionView.register(viewType: TFCollectionReusableView.self, kind: UICollectionView.elementKindSectionHeader)
    collectionView.backgroundColor = DSKitAsset.Color.neutral600.color
    collectionView.isScrollEnabled = false
    collectionView.dataSource = self
    return collectionView
  }()

  public override func makeUI() {
    addSubview(collectionView)
    collectionView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }
  }
}

extension TagCollectionView: UICollectionViewDataSource {

  public func numberOfSections(in collectionView: UICollectionView) -> Int {
    return self.sections.count
  }
  public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    guard self.sections.indices.contains(section) else { return 0 }
    guard section < 2 else {
      return 1
    }
    return self.sections[section].items.count
  }

  public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard self.sections.indices.contains(indexPath.section) else { return collectionView.dequeueFallbackCell(for: indexPath) }

    switch indexPath.section {
    case 0, 1:
      let items = self.sections[indexPath.section].items
      guard items.indices.contains(indexPath.item) else { return collectionView.dequeueFallbackCell(for: indexPath) }
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: TagCollectionViewCell.reuseIdentifier,
        for: indexPath
      ) as? TagCollectionViewCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      let item = items[indexPath.item]
      cell.bind(TagItemViewModel(emojiCode: item.emojiCode, title: item.name))
      return cell
    default:
      guard let cell = collectionView.dequeueReusableCell(
        withReuseIdentifier: ProfileIntroduceCell.reuseIdentifier,
        for: indexPath
      ) as? ProfileIntroduceCell else {
        return collectionView.dequeueFallbackCell(for: indexPath)
      }
      cell.bind(self.sections[indexPath.section].introduce)
      return cell
    }
  }

  public func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
    guard self.sections.indices.contains(indexPath.section) else {
      return collectionView.dequeueFallbackReusableView(ofKind: kind, for: indexPath)
    }
    guard let header = collectionView.dequeueReusableSupplementaryView(
      ofKind: kind,
      withReuseIdentifier: TFCollectionReusableView.reuseIdentifier,
      for: indexPath
    ) as? TFCollectionReusableView else {
      return collectionView.dequeueFallbackReusableView(ofKind: kind, for: indexPath)
    }
    header.title = self.sections[indexPath.section].header
    return header
  }
}
