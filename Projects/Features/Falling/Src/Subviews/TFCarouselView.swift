//
//  TFCarouselView.swift
//  Falling
//
//  Created by Kanghos on 6/29/24.
//

import Foundation

import UIKit

import DSKit

final class TFCarouselView: TFBaseView {

  lazy var collectionView = TFBaseCollectionView(frame: .zero, collectionViewLayout: createLayout())

  lazy var pageControl = UIPageControl().then {
    $0.backgroundStyle = .minimal
    $0.allowsContinuousInteraction = false
    $0.accessibilityLabel = "프로필 사진"
  }

  func register<T: UICollectionViewCell>(cellType: T.Type) {
    collectionView.register(cellType: cellType.self)
  }

  override func makeUI() {
    collectionView.isScrollEnabled = false

    addSubviews(collectionView, pageControl)

    collectionView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    pageControl.snp.makeConstraints {
      $0.centerX.equalToSuperview()
      $0.height.equalTo(6)
      $0.bottom.equalToSuperview().inset(12)
    }
  }

  // MARK: pageControl
  private func createLayout() -> UICollectionViewLayout {
    let sectionLayout: NSCollectionLayoutSection = .horizontalListSection()
    sectionLayout.visibleItemsInvalidationHandler = { [weak self] (items, offset, environment) in
      guard let self = self else { return }
      let containerWidth = self.collectionView.bounds.width
      let midX = offset.x + containerWidth / 2

      let target = items.min(by: {
        abs($0.frame.midX - midX) < abs($1.frame.midX - midX)
      })

      if let index = target?.indexPath.item, self.pageControl.currentPage != index {
        self.pageControl.currentPage = index
        self.updatePageIndicatorImages()
        self.updatePageAccessibilityValue()
      }
    }
    return UICollectionViewCompositionalLayout(section: sectionLayout)
  }

  func configurePageCount(_ count: Int) {
    pageControl.numberOfPages = count
    pageControl.currentPage = 0
    pageControl.isHidden = count <= 1
    updatePageIndicatorImages()
    updatePageAccessibilityValue()
  }

  private func updatePageIndicatorImages() {
    let normalDot = circleImage(
      diameter: 6,
      color: DSKitAsset.Color.neutral50.color.withAlphaComponent(0.45)
    )
    let currentDot = circleImage(
      diameter: 6,
      color: DSKitAsset.Color.primary500.color
    )

    pageControl.preferredIndicatorImage = normalDot

    guard pageControl.numberOfPages > 0 else { return }

    for index in 0..<pageControl.numberOfPages {
      let image = index == pageControl.currentPage ? currentDot : normalDot
      pageControl.setIndicatorImage(image, forPage: index)
    }
  }

  private func updatePageAccessibilityValue() {
    guard pageControl.numberOfPages > 1 else {
      pageControl.accessibilityValue = nil
      return
    }
    pageControl.accessibilityValue = "\(pageControl.currentPage + 1)/\(pageControl.numberOfPages)"
  }

  private func circleImage(diameter: CGFloat, color: UIColor) -> UIImage {
    let r = UIGraphicsImageRenderer(size: CGSize(width: diameter, height: diameter))
    return r.image { ctx in
      color.setFill()
      UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: diameter, height: diameter)).fill()
    }.withRenderingMode(.alwaysOriginal)
  }
}
