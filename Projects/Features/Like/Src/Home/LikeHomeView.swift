//
//  LikeHomeView.swift
//  Like
//
//  Created by Kanghos on 2023/12/20.
//

import UIKit

import Core
import DSKit

final class HeartListView: TFBaseView {
  enum Metric {
    static let horizontalPadding: CGFloat = 14
  }
  lazy var visualEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .regular))

  var needPaging: Bool {
    collectionView.contentOffset.y + collectionView.frame.height > collectionView.contentSize.height - 100
  }

  lazy var collectionView: UICollectionView = {
    let layout = createLayout(horizontalPadding: Metric.horizontalPadding)
    let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    collectionView.backgroundColor = DSKitAsset.Color.neutral700.color
    collectionView.backgroundView = self.emptyView
    collectionView.refreshControl = self.refreshControl
    return collectionView
  }()

  lazy var refreshControl: UIRefreshControl = {
    let refreshControl = UIRefreshControl()
    return refreshControl
  }()

  let retryButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.title = "다시 시도"
    configuration.image = UIImage(systemName: "arrow.clockwise")
    configuration.imagePadding = 8
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    button.configuration = configuration
    button.accessibilityHint = "좋아요 목록을 처음부터 다시 불러옵니다."
    return button
  }()

  private let loadingIndicator = UIActivityIndicatorView(style: .large)

  private let errorLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.textColor = DSKitAsset.Color.neutral300.color
    label.numberOfLines = 0
    label.textAlignment = .center
    return label
  }()

  private lazy var errorStackView: UIStackView = {
    let stackView = UIStackView(arrangedSubviews: [errorLabel, retryButton])
    stackView.axis = .vertical
    stackView.alignment = .fill
    stackView.spacing = 18
    stackView.isHidden = true
    return stackView
  }()

  let emptyView = TFEmptyView(
    image: DSKitAsset.Bx.noLike.image,
    title: "아직 도착한 하트가 없어요.",
    subTitle: "오늘의 주제에서 무디를 만나면\n나를 좋아한 사람이 여기에 모여요.",
    buttonTitle: "무디들 만나러 가기"
  )

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    emptyView.button.isHidden = true
    emptyView.isHidden = true

    self.addSubviews(collectionView, loadingIndicator, errorStackView, visualEffectView)

    loadingIndicator.color = DSKitAsset.Color.primary500.color
    loadingIndicator.hidesWhenStopped = true
    loadingIndicator.snp.makeConstraints {
      $0.center.equalToSuperview()
    }

    errorStackView.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }

    retryButton.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(52)
    }

    visualEffectView.isHidden = true
    visualEffectView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    collectionView.snp.makeConstraints {
      $0.top.equalToSuperview()
      $0.leading.trailing.bottom.equalTo(self.safeAreaLayoutGuide)
    }

    registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) {
      (view: Self, _: UITraitCollection) in
      view.updateCollectionLayout()
    }
  }

  func setHasContent(_ hasContent: Bool) {
    emptyView.isHidden = hasContent
  }

  func render(_ state: LikeListLoadState) {
    switch state {
    case .idle:
      accessibilityElements = nil
      loadingIndicator.stopAnimating()
      errorStackView.isHidden = true
    case .loading:
      accessibilityElements = nil
      emptyView.isHidden = true
      errorStackView.isHidden = true
      loadingIndicator.startAnimating()
    case .loaded:
      accessibilityElements = nil
      loadingIndicator.stopAnimating()
      errorStackView.isHidden = true
    case let .error(message):
      emptyView.isHidden = true
      loadingIndicator.stopAnimating()
      errorLabel.text = message
      errorStackView.isHidden = false
      accessibilityElements = [errorLabel, retryButton]
      UIAccessibility.post(notification: .screenChanged, argument: errorLabel)
    }
  }

  func createLayout(horizontalPadding: CGFloat) -> UICollectionViewLayout {
    let layout = UICollectionViewFlowLayout()
    layout.itemSize = itemSize(horizontalPadding: horizontalPadding)
//    layout.headerReferenceSize = CGSize(width: UIScreen.main.bounds.width, height: 44)
    layout.minimumLineSpacing = 8
    layout.scrollDirection = .vertical

    return layout
  }

  private func updateCollectionLayout() {
    guard let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else {
      return
    }
    layout.itemSize = itemSize(horizontalPadding: Metric.horizontalPadding)
    layout.invalidateLayout()
  }

  private func itemSize(horizontalPadding: CGFloat) -> CGSize {
    let width = UIScreen.main.bounds.width - horizontalPadding * 2
    let height = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
      ? CGFloat(282)
      : width * (128 / 358)
    return CGSize(width: width, height: height)
  }
}
