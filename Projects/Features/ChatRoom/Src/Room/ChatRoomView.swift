//
//  ChatRoomView.swift
//  ChatInterface
//
//  Created by Kanghos on 2024/01/14.
//

import UIKit

import DSKit
import Domain

final class ChatRoomView: TFBaseView {

  lazy var visualEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .regular))
  lazy var backButton: UIBarButtonItem = .backButton
  lazy var exitButton: UIBarButtonItem = .exit
  lazy var reportButton: UIBarButtonItem = .report
  lazy var topicBar = TFTopicBannerView()
  private lazy var emptyTitleLabel: UILabel = {
    let label = UILabel()
    label.font = UIFont.thtSubTitle1Sb
    label.textColor = DSKitAsset.Color.neutral50.color
    label.textAlignment = .center
    label.numberOfLines = 0
    return label
  }()
  private lazy var emptyDescriptionLabel: UILabel = {
    let label = UILabel()
    label.font = UIFont.thtP2R
    label.textColor = DSKitAsset.Color.neutral300.color
    label.textAlignment = .center
    label.numberOfLines = 0
    return label
  }()
  private lazy var emptyStateView: UIStackView = {
    let stackView = UIStackView(arrangedSubviews: [emptyTitleLabel, emptyDescriptionLabel])
    stackView.axis = .vertical
    stackView.alignment = .fill
    stackView.spacing = 8
    stackView.isHidden = true
    stackView.isAccessibilityElement = true
    return stackView
  }()
  lazy var openerButton: UIButton = {
    let button = UIButton(type: .system)
    var config = UIButton.Configuration.filled()
    config.baseBackgroundColor = DSKitAsset.Color.neutral600.color
    config.baseForegroundColor = DSKitAsset.Color.neutral50.color
    config.cornerStyle = .capsule
    config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
    config.title = "주제로 첫 메시지 시작하기"
    button.configuration = config
    button.titleLabel?.font = UIFont.thtSubTitle2Sb
    button.isHidden = true
    button.accessibilityLabel = "주제로 첫 메시지 시작하기"
    button.accessibilityHint = "오늘의 주제를 바탕으로 메시지 초안을 입력합니다."
    return button
  }()
  private lazy var safetyGuideLabel: UILabel = {
    let label = UILabel()
    label.text = "첫 만남은 공개된 장소에서, 금전 요구나 외부 링크 요청은 바로 신고해주세요."
    label.font = UIFont.thtCaption1R
    label.textColor = DSKitAsset.Color.neutral400.color
    label.textAlignment = .center
    label.numberOfLines = 0
    label.isHidden = true
    return label
  }()
  private(set) lazy var chatInputView = ChatInputView()
  private(set) var dataSource: DataSource!

  lazy var collectionView: UICollectionView = {
    let layout = UICollectionViewCompositionalLayout.bubbleLayoutWithHeader()
    let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    collectionView.refreshControl = self.refreshControl
    collectionView.backgroundColor = DSKitAsset.Color.neutral700.color
    collectionView.keyboardDismissMode = .interactive
    return collectionView
  }()

  lazy var refreshControl = UIRefreshControl()

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color
    self.addSubviews(topicBar, collectionView, emptyStateView, safetyGuideLabel, openerButton, chatInputView, visualEffectView)

    topicBar.snp.makeConstraints {
      $0.top.leading.trailing.equalTo(safeAreaLayoutGuide ).inset(10)
    }

    visualEffectView.isHidden = true
    visualEffectView.snp.makeConstraints {
      $0.edges.equalToSuperview()
    }

    collectionView.snp.makeConstraints {
      $0.top.equalTo(topicBar.snp.bottom)
      $0.leading.trailing.equalToSuperview()
    }
    emptyStateView.snp.makeConstraints {
      $0.centerX.equalTo(collectionView)
      $0.centerY.equalTo(collectionView).offset(-12)
      $0.leading.trailing.equalToSuperview().inset(32)
    }
    safetyGuideLabel.snp.makeConstraints {
      $0.top.equalTo(collectionView.snp.bottom).offset(8)
      $0.leading.trailing.equalToSuperview().inset(16)
    }
    openerButton.snp.makeConstraints {
      $0.top.equalTo(safetyGuideLabel.snp.bottom).offset(8)
      $0.leading.trailing.equalToSuperview().inset(16)
      $0.height.equalTo(44)
    }
    chatInputView.snp.makeConstraints {
      $0.top.equalTo(openerButton.snp.bottom).offset(8)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(50).priority(.low)
    }
    chatInputView.bottomAnchor.constraint(equalTo: self.keyboardLayoutGuide.topAnchor).isActive = true
  }

  func topicBind(_ title: String, _ content: String) {
    self.topicBar.bind(title: title, content: content)
    openerButton.accessibilityValue = content
  }

  func markOpenerDrafted() {
    var config = openerButton.configuration
    config?.title = "초안 다시 넣기"
    openerButton.configuration = config
    openerButton.accessibilityLabel = "초안 다시 넣기"
    openerButton.accessibilityHint = "오늘의 주제를 바탕으로 메시지 초안을 다시 입력합니다."
  }

  func setOpenerHidden(_ isHidden: Bool) {
    openerButton.isHidden = isHidden
  }

  func setSafetyGuideHidden(_ isHidden: Bool) {
    safetyGuideLabel.isHidden = isHidden
  }

  func setEmptyStateHidden(_ isHidden: Bool, info: ChatRoomInfo, isConnected: Bool) {
    emptyStateView.isHidden = isHidden
    guard !isHidden else { return }

    if info.isChatAble && !isConnected {
      emptyTitleLabel.text = "채팅방에 연결 중이에요"
      emptyDescriptionLabel.text = "잠시 후 메시지를 보낼 수 있어요."
    } else if info.isChatAble {
      emptyTitleLabel.text = "아직 첫 메시지가 없어요"
      emptyDescriptionLabel.text = "오늘의 주제를 가볍게 이어서 대화를 시작해보세요."
    } else {
      emptyTitleLabel.text = "채팅을 이어갈 수 없어요"
      emptyDescriptionLabel.text = "상대와의 채팅 가능 시간이 끝났거나 대화가 종료된 상태예요."
    }
    emptyStateView.accessibilityLabel = [emptyTitleLabel.text, emptyDescriptionLabel.text]
      .compactMap { $0 }
      .joined(separator: ", ")
  }

  func setChatInputEnabled(_ isEnabled: Bool) {
    chatInputView.setInputEnabled(isEnabled)
  }

  @discardableResult
  func applyTopicOpener(_ info: ChatRoomInfo) -> String {
    let subject = info.talkSubject.trimmingCharacters(in: .whitespacesAndNewlines)
    let issue = info.talkIssue.trimmingCharacters(in: .whitespacesAndNewlines)
    let draft: String

    if subject.isEmpty && issue.isEmpty {
      draft = "안녕하세요 :)"
    } else if issue.isEmpty {
      draft = "\(subject) 얘기로 시작해볼까요?"
    } else {
      draft = "\(issue) 저는 이렇게 생각해요. 어떻게 생각하세요?"
    }

    chatInputView.setDraft(draft)
    return draft
  }
}


#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct ChatRoomViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
      UIViewPreview {
        let view = ChatRoomView()
        view.topicBind("반려동물", "반려동물과 함께 사는 일상은 어떤가요?")
          view.setupDataSource()
          view.applySnapshot(items: [])
        return view
      }
      .previewLayout(.sizeThatFits)
  }
}
#endif

extension ChatRoomView {
  typealias Model = ChatViewSectionItem
  typealias DataSource = UICollectionViewDiffableDataSource<Date, Model>
  typealias Snapshot = NSDiffableDataSourceSnapshot<Date, Model>
  typealias OutgoingCellRegistration = UICollectionView.CellRegistration<OutgoingBubbleCell, BubbleReactor>
  typealias IncomingCellRegistration = UICollectionView.CellRegistration<IncomingBubbleCell, BubbleReactor>
  typealias DateReusableViewRegistration = UICollectionView.SupplementaryRegistration<DateReusableView>

  func setupDataSource() {
    let bubbleRegistration = OutgoingCellRegistration { cell, _, item in
      cell.bind(reactor: item)
    }

    let myBubbleRegistration = IncomingCellRegistration { cell, _, item in
      cell.bind(reactor: item)
    }

    let dateSupplementRegistration = DateReusableViewRegistration(elementKind: UICollectionView.elementKindSectionHeader) { [weak self] supplementaryView, elementKind, indexPath in
      let date = self?.dataSource.sectionIdentifier(for: indexPath.section)
      let formatter = DateFormatter()
      formatter.dateStyle = .medium
      formatter.timeStyle = .none
      
      supplementaryView.bind(formatter.string(from: date ?? .now))
    }

    self.dataSource = DataSource(collectionView: self.collectionView) { collectionView, indexPath, item in
      switch item.type {
      case .incoming:
        collectionView.dequeueConfiguredReusableCell(using: myBubbleRegistration, for: indexPath, item: item.reactor)
      case .outgoing:
        collectionView.dequeueConfiguredReusableCell(using: bubbleRegistration, for: indexPath, item: item.reactor)
      }
    }

    self.dataSource.supplementaryViewProvider = { collectionView, kind, indexPath in
      collectionView.dequeueConfiguredReusableSupplementary(using: dateSupplementRegistration, for: indexPath)
    }

    applySnapshot(items: [])
  }

  func applySnapshot(items: [ChatViewSection]) {
    var snapshot = Snapshot()
    
    snapshot.appendSections(items.map(\.date))
    
    items.forEach { section in
      snapshot.appendItems(section.items, toSection: section.date)
    }

    dataSource.apply(snapshot)
  }
  
  func scrollToBottom() {
    collectionView.scrollToBottom()
  }
}

extension UICollectionView {
    func scrollToBottom(animated: Bool = true) {
        DispatchQueue.main.async {
            let sections = self.numberOfSections
            guard sections > 0 else { return }
            
            let lastSection = sections - 1
            let itemCount = self.numberOfItems(inSection: lastSection)
            guard itemCount > 0 else { return }
            
            let indexPath = IndexPath(item: itemCount - 1, section: lastSection)
            self.scrollToItem(at: indexPath, at: .bottom, animated: animated)
        }
    }
}
