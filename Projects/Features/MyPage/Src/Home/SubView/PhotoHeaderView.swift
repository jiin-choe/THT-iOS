//
//  PhotoHeaderView.swift
//  MyPage
//
//  Created by Kanghos on 6/6/24.
//

import UIKit

import DSKit

import Then
import SnapKit

protocol PhotoHeaderViewDelegate: AnyObject {
  func didTapPhotoEditButton(_ index: Int)
  func didTapPhotoAddButton(_ index: Int)
  func didTapNicknameEditButton(_ nickname: String)
  func didTapProfileCoachingAction(_ action: ProfileCoachingAction)
}

struct PhotoHeaderModel {
  var dataSource: [PhotoHeaderCellViewModel]
  var nickname: String
  var profileScoreText: String = "선택 프로필 0 / 7"
  var profileCoachingText: String = "선택 정보는 가입 후 천천히 추가할 수 있어요."
  var nextActionText: String?
  var nextAction: ProfileCoachingAction?
  var profileProgress: Double = 0
}

final class PhotoHeaderView: UICollectionReusableView {
  weak var delegate: PhotoHeaderViewDelegate?

  var model: PhotoHeaderModel?

  var dataSource: [PhotoHeaderCellViewModel] = [
    .init(cellType: .required),
    .init(cellType: .optional),
    .init(cellType: .optional)
  ] {
    didSet {
      DispatchQueue.main.async {
        self.photoCollectionView.reloadData()
      }
    }
  }
  
  var photoUpdate: (() -> Void)?

  private(set) lazy var nicknameLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtH5Sb
    $0.text = "닉네임"
  }

  private(set) lazy var nicknameEditButton = UIButton().then {
    $0.setImage(DSKitAsset.Image.Icons.edit.image, for: .normal)
    $0.addAction(UIAction { [weak self] _ in
      self?.delegate?.didTapNicknameEditButton("닉네임")
    }, for: .touchUpInside)
  }

  private(set) lazy var photoCollectionView: UICollectionView = {
    let layout = UICollectionViewFlowLayout()
    let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    collectionView.register(cellType: PhotoHeaderViewCollectionViewCell.self)
    collectionView.backgroundColor = DSKitAsset.Color.neutral600.color
    collectionView.isScrollEnabled = false
    collectionView.dataSource = self
    collectionView.delegate = self
    collectionView.backgroundColor = .clear
    return collectionView
  }()

  private lazy var descriptionLabel = UILabel().then {
    $0.text = "사진과 소개를 채우면 더 좋은 무디를 만날 수 있어요."
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.numberOfLines = 2
    $0.font = .thtCaption1R
  }

  private lazy var completionLabel = UILabel().then {
    $0.text = "프로필 완성도 0%"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtCaption1Sb
  }

  private lazy var nextActionButton = UIButton(type: .system).then {
    $0.setTitleColor(DSKitAsset.Color.primary500.color, for: .normal)
    $0.titleLabel?.font = .thtCaption1Sb
    $0.titleLabel?.numberOfLines = 2
    $0.titleLabel?.textAlignment = .right
    $0.contentHorizontalAlignment = .trailing
    $0.addAction(UIAction { [weak self] _ in
      guard let action = self?.model?.nextAction else { return }
      self?.delegate?.didTapProfileCoachingAction(action)
    }, for: .touchUpInside)
  }

  private lazy var progressTrackView = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral600.color
    $0.layer.cornerRadius = 3
    $0.clipsToBounds = true
  }

  private lazy var progressFillView = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.primary500.color
    $0.layer.cornerRadius = 3
    $0.clipsToBounds = true
  }

  lazy var container = UIView().then {
    $0.backgroundColor = DSKitAsset.Color.neutral700.color
  }

  override init(frame: CGRect) {
    super.init(frame: frame)
    makeUI()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func makeUI() {
    self.addSubview(container)
    container.addSubviews(
      nicknameLabel, nicknameEditButton,
      photoCollectionView,
      completionLabel, nextActionButton,
      progressTrackView,
      descriptionLabel
    )
    progressTrackView.addSubview(progressFillView)
    container.snp.makeConstraints {
      $0.top.bottom.equalToSuperview().priority(.high)
      $0.leading.trailing.equalToSuperview()
    }
    nicknameLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(20)
      $0.leading.equalToSuperview()
    }

    nicknameEditButton.snp.makeConstraints {
      $0.centerY.equalTo(nicknameLabel)
      $0.leading.equalTo(nicknameLabel.snp.trailing).offset(10)
    }

    photoCollectionView.snp.makeConstraints {
      $0.top.equalTo(nicknameLabel.snp.bottom).offset(20)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(150) .priority(.low)
    }

    descriptionLabel.snp.makeConstraints {
      $0.top.equalTo(progressTrackView.snp.bottom).offset(10)
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalToSuperview().offset(-10)
    }

    completionLabel.snp.makeConstraints {
      $0.top.equalTo(photoCollectionView.snp.bottom).offset(14)
      $0.leading.equalToSuperview()
      $0.height.greaterThanOrEqualTo(18)
    }

    nextActionButton.snp.makeConstraints {
      $0.centerY.equalTo(completionLabel)
      $0.leading.greaterThanOrEqualTo(completionLabel.snp.trailing).offset(12)
      $0.trailing.equalToSuperview()
      $0.height.greaterThanOrEqualTo(44)
    }

    progressTrackView.snp.makeConstraints {
      $0.top.equalTo(completionLabel.snp.bottom).offset(8)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(6)
    }

    progressFillView.snp.makeConstraints {
      $0.top.leading.bottom.equalToSuperview()
      $0.width.equalToSuperview().multipliedBy(0.01)
    }
  }
  func bind(model: PhotoHeaderModel) {
    self.dataSource = model.dataSource
    self.nicknameLabel.text = model.nickname
    self.completionLabel.text = model.profileScoreText
    self.descriptionLabel.text = model.profileCoachingText
    self.model = model
    self.nextActionButton.setTitle(model.nextActionText, for: .normal)
    self.nextActionButton.isHidden = model.nextAction == nil
    self.nextActionButton.accessibilityLabel = model.nextActionText
    let actionText = model.nextActionText.map { " \($0)" } ?? ""
    self.accessibilityLabel = "\(model.nickname), \(model.profileScoreText). \(model.profileCoachingText)\(actionText)"
    let progress = max(0.01, min(model.profileProgress, 1))
    progressFillView.snp.remakeConstraints {
      $0.top.leading.bottom.equalToSuperview()
      $0.width.equalToSuperview().multipliedBy(progress)
    }
  }
}

extension PhotoHeaderView: UICollectionViewDataSource {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return 3
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    let cell = collectionView.dequeueReusableCell(
      for: indexPath,
      cellType: PhotoHeaderViewCollectionViewCell.self
    )

    let viewModel: PhotoHeaderCellViewModel

    viewModel = dataSource.indices.contains(indexPath.item)
      ? dataSource[indexPath.item]
      : PhotoHeaderCellViewModel(cellType: indexPath.item == 0 ? .required : .optional)
    cell.bind(viewModel)
    cell.addButtonTap = { [weak self] in
      self?.delegate?.didTapPhotoAddButton(indexPath.item)
    }
    cell.editButtonTap = { [weak self] in
      self?.delegate?.didTapPhotoEditButton(indexPath.item)
    }
    return cell
  }
}

extension PhotoHeaderView: UICollectionViewDelegate {
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    delegate?.didTapPhotoEditButton(indexPath.item)
  }
}

extension PhotoHeaderView: UICollectionViewDelegateFlowLayout {
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    let ratio: Double = 106/140
    let width = (collectionView.bounds.width - 40) / 3
    let height = width / ratio
    return CGSize(width: width, height: height)
  }
}
