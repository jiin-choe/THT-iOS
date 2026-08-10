//
//  CollectionViewLayout+Util.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/21.
//

import UIKit
import DSKit

extension UICollectionViewLayout {
  static func photoPickLayout(slotCount: Int = 3) -> UICollectionViewLayout {
    let layout = UICollectionViewCompositionalLayout {
      (sectionIndex: Int, layoutEnvironment: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection? in

      if slotCount == 1 {
        let width = layoutEnvironment.container.effectiveContentSize.width
        let cardWidth = min(width, 220.adjusted)
        let item = NSCollectionLayoutItem(
          layoutSize: NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
          )
        )
        let group = NSCollectionLayoutGroup.horizontal(
          layoutSize: NSCollectionLayoutSize(
            widthDimension: .absolute(cardWidth),
            heightDimension: .fractionalHeight(1)
          ),
          subitems: [item]
        )
        let section = NSCollectionLayoutSection(group: group)
        let horizontalInset = max(0, (width - cardWidth) / 2)
        section.contentInsets = NSDirectionalEdgeInsets(
          top: 0,
          leading: horizontalInset,
          bottom: 0,
          trailing: horizontalInset
        )
        return section
      }

      let leadingItem = NSCollectionLayoutItem(
        layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.65),
                                           heightDimension: .fractionalHeight(1.0)))
//      leadingItem.contentInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 16.adjusted)

      let trailingItem = NSCollectionLayoutItem(
        layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                           heightDimension: .fractionalHeight(0.5)))
//      trailingItem.contentInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 0)

      let trailingGroup = NSCollectionLayoutGroup.vertical(
        layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.35),
                                           heightDimension: .fractionalHeight(1.0)),
        repeatingSubitem: trailingItem, count: 2)
      trailingGroup.interItemSpacing = .fixed(14.adjustedH)

      let nestedGroup = NSCollectionLayoutGroup.horizontal(
        layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                           heightDimension: .fractionalHeight(1.0)),
        subitems: [leadingItem, trailingGroup])
      nestedGroup.interItemSpacing = .fixed(16.adjusted)
      let section = NSCollectionLayoutSection(group: nestedGroup)
      return section

    }
    return layout
  }
}
