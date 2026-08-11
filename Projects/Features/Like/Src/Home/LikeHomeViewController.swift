//
//  LikeViewController.swift
//  LikeInterface
//
//  Created by Kanghos on 2023/12/07.
//

import UIKit

import Core
import DSKit

import Domain

import LikeInterface

public final class LikeHomeViewController: TFBaseViewController {
  var onNotificationCenter: (() -> Void)?
  private lazy var mainView = HeartListView()
  private var dataSource: DataSource!
  private var pendingLikeIndices = Set<Int>()
  private let cellUpdateTrigger = PublishRelay<Like>()
  private let cellButtonSubject = PublishSubject<LikeCellButtonAction>()
  private var didPositionRenewalPreview = false
  private var didOpenNotificationCenterPreview = false

  private let viewModel: LikeHomeViewModel

  init(viewModel: LikeHomeViewModel) {
    self.viewModel = viewModel
    super.init(nibName: nil, bundle: nil)
  }

  public override func loadView() {
    self.view = mainView
  }

  public override func navigationSetting() {
    super.navigationSetting()

    navigationItem.title = "나를 좋아요한 무디"
    let noti = UIBarButtonItem(
      image: DSKitAsset.Image.Icons.bell.image,
      style: .plain,
      target: self,
      action: #selector(openNotificationCenter)
    )
    noti.accessibilityLabel = "알림"
    navigationItem.rightBarButtonItem = noti
  }

  @objc private func openNotificationCenter() {
    onNotificationCenter?()
  }

  private func openNotificationCenterPreviewIfNeeded() {
#if DEBUG
    guard UserDefaults.standard.bool(forKey: "notificationCenterProductionRoute") else { return }
    guard didOpenNotificationCenterPreview == false else { return }
    didOpenNotificationCenterPreview = true
    DispatchQueue.main.async { [weak self] in
      self?.onNotificationCenter?()
    }
#endif
  }

  public override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    positionRenewalPreviewIfNeeded()
    openNotificationCenterPreviewIfNeeded()
  }

  public override func bindViewModel() {
    self.mainView.collectionView.delegate = self

    // FIXME: 프로필 닫을때 ViewWillAppear 호출됨
    let initialTrigger = Driver.just(())

    let refreshControl = self.mainView.refreshControl.rx.controlEvent(.valueChanged)
      .asDriver()

    let pagingTrigger = self.mainView.collectionView.rx.didEndDragging
      .asDriver()
      .compactMap { [weak self] endDrag -> Void? in
        if endDrag && self?.mainView.needPaging == true {
          return
        }
        return nil
      }

    let input = LikeHomeViewModel.Input(
      initialTrigger: initialTrigger,
      refreshTrigger: refreshControl,
      retryTrigger: mainView.retryButton.rx.tap.asDriver(),
      cellButtonAction: cellButtonSubject.asDriverOnErrorJustEmpty(),
      pagingTrigger: pagingTrigger,
      cellUpdateTrigger: cellUpdateTrigger.asSignal()
    )

    let output = viewModel.transform(input: input)

    self.setupDataSource(
      observer: cellButtonSubject.asObserver(),
      output: output
    )

    // likeList 와 pagingList가 분리되어 있을 필요가 없어 보임
    // 토픽별로 모아서 보여줘야 하는데 서버에서 Response가 토픽별로 오지 않는다면 스크롤시 상위 토픽에 추가될 가능성이 있음.
    // 토픽별로 모아서 Response 가 오는지 확인 필요 -> 위에 추가되어도 괜찮다고 확인함
    // 레드닷: 1. 액션 존재할때 2. 페이지에서 나갈때
    output.likeList
      .do(onNext: { [weak self] list in
        self?.mainView.setHasContent(list.isEmpty == false)
      })
      .drive(onNext: { [weak self] list in
        self?.applyItemsToDataSource(list)
      })
      .disposed(by: disposeBag)

    output.loadState
      .drive(with: self) { owner, state in
        owner.mainView.render(state)
      }
      .disposed(by: disposeBag)

    output.isRefreshing
      .drive(with: self) { owner, isRefreshing in
        if isRefreshing == false && owner.mainView.refreshControl.isRefreshing {
          owner.mainView.refreshControl.endRefreshing()
        }
      }
      .disposed(by: disposeBag)

    output.pendingLikeIndices
      .drive(with: self) { owner, pending in
        owner.pendingLikeIndices = pending
        let isDecisionLocked = pending.isEmpty == false
        let snapshot = owner.dataSource.snapshot()
        snapshot.itemIdentifiers.forEach { item in
          guard
            let indexPath = owner.dataSource.indexPath(for: item),
            let cell = owner.mainView.collectionView.cellForItem(at: indexPath) as? LikeCVCell
          else { return }
          cell.setPending(
            isDecisionLocked,
            showsProgress: pending.contains(item.likeIdx)
          )
        }
      }
      .disposed(by: disposeBag)

    output.isBlurHidden
      .emit(to: mainView.visualEffectView.rx.isHidden)
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)
  }

}

extension LikeHomeViewController {
  typealias DataSource = UICollectionViewDiffableDataSource<String, Like>
  typealias Snapshot = NSDiffableDataSourceSnapshot<String, Like>

  private func setupDataSource<O: ObserverType>(observer: O, output: LikeHomeViewModel.Output) where O.Element == LikeCellButtonAction {

    let likeCellRegistration = UICollectionView.CellRegistration<LikeCVCell, Like> { [weak self] cell, indexPath, item in
      cell.bind(observer, like: item)
      let pending = self?.pendingLikeIndices ?? []
      cell.setPending(
        pending.isEmpty == false,
        showsProgress: pending.contains(item.likeIdx)
      )
    }

    let noticeHeaderRegistration = UICollectionView.SupplementaryRegistration<LikeNoticeHeader>(elementKind: UICollectionView.elementKindSectionHeader) { [weak self] supplementaryView, elementKind, indexPath in
      let sections = self?.dataSource.snapshot().sectionIdentifiers ?? []
      if sections.indices.contains(indexPath.section) {
        supplementaryView.set(sections[indexPath.section])
      }
      output.headerLabel
        .drive(onNext: { component in
          supplementaryView.bind(component)
        })
        .disposed(by: supplementaryView.disposeBag)
    }

    let headerRegistration = UICollectionView.SupplementaryRegistration<LikeTitleHeader>(elementKind: UICollectionView.elementKindSectionHeader) { [weak self] supplementaryView, elementKind, indexPath in
      let sections = self?.dataSource.snapshot().sectionIdentifiers ?? []
      guard sections.indices.contains(indexPath.section) else {
        supplementaryView.title = nil
        return
      }
      let sectionTitle = sections[indexPath.section]
      supplementaryView.title = sectionTitle
    }

    dataSource = DataSource(
      collectionView: mainView.collectionView,
      cellProvider: { collectionView, indexPath, itemIdentifier in
        return collectionView.dequeueConfiguredReusableCell(
          using: likeCellRegistration,
          for: indexPath,
          item: itemIdentifier
        )
      }
    )

    dataSource.supplementaryViewProvider = { (view, kind, index) in
      index.section == 0
      ? view.dequeueConfiguredReusableSupplementary(using: noticeHeaderRegistration, for: index)
      : view.dequeueConfiguredReusableSupplementary(using: headerRegistration, for: index)
    }
  }

  private func applyItemsToDataSource(_ items: [LikeTopicSection]) {
    var snapshot = Snapshot()

    snapshot.appendSections(items.filter { !$1.isEmpty }.map { $0.key })

    if !items.isEmpty {
      for (topic, list) in items {
        guard !list.isEmpty else { continue }
        snapshot.appendItems(list, toSection: topic)
      }
    }

    dataSource.apply(snapshot, animatingDifferences: true) { [weak self] in
      self?.positionRenewalPreviewIfNeeded()
    }
  }

  private func positionRenewalPreviewIfNeeded() {
#if DEBUG
    guard UserDefaults.standard.bool(forKey: "renewalPreview") else { return }
    guard didPositionRenewalPreview == false else { return }
    guard dataSource?.snapshot().numberOfItems ?? 0 > 0 else { return }

    didPositionRenewalPreview = true
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      self.mainView.collectionView.layoutIfNeeded()
      self.mainView.collectionView.setContentOffset(
        CGPoint(x: 0, y: -self.mainView.collectionView.adjustedContentInset.top),
        animated: false
      )
    }
#endif
  }
}

extension LikeHomeViewController: UICollectionViewDelegateFlowLayout {
  public func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
    guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
    cellUpdateTrigger.accept(item)
  }

  public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
    guard pendingLikeIndices.isEmpty else { return }
    cellButtonSubject.onNext(.profile(item))
  }

  public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
    section == 0
    ? CGSize(
      width: collectionView.frame.width,
      height: UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory ? 260 : 176
    )
    : CGSize(width: collectionView.frame.width, height: 44)
  }

}
