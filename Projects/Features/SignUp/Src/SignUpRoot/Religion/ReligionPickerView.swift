//
//  ReligionPickerView.swift
//  SignUpInterface
//
//  Created by Kanghos on 2024/04/25.
//

import UIKit

import DSKit

final class ReligionPickerView: TFBaseView {
  lazy var titleLabel = UILabel.setTargetBold(text: "종교를 알려주세요", target: "종교", font: .thtH1B, targetFont: .thtH1B)

  lazy var ReligionPickerView = UICollectionView(
    frame: .zero,
    collectionViewLayout: UICollectionViewFlowLayout().then {
      $0.minimumLineSpacing = 16.adjustedH
      $0.minimumInteritemSpacing = 16.adjustedH
    }
  ).then {
    $0.register(cellType: ReligionPickerCell.self)
    $0.backgroundColor = DSKitAsset.Color.neutral700.color
    $0.showsHorizontalScrollIndicator = false
    $0.showsVerticalScrollIndicator = false
    $0.isScrollEnabled = false
    $0.delegate = self

    $0.delaysContentTouches = false
    $0.canCancelContentTouches = true
  }

  lazy var descriptionView = TFOneLineDescriptionView(description: "마이페이지에서 변경가능합니다.")

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA (선택 단계 · 진입 후 프로필)
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.religion)

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  var collectionViewHeightConstraint: NSLayoutConstraint?

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    addSubviews(
      progressBar,
      titleLabel,
      ReligionPickerView,
      descriptionView,
      nextBtn
    )

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    ReligionPickerView.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(35)
      $0.leading.trailing.equalTo(titleLabel)
    }

    self.collectionViewHeightConstraint = ReligionPickerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 100)
    collectionViewHeightConstraint?.isActive = true

    descriptionView.snp.makeConstraints {
      $0.top.equalTo(ReligionPickerView.snp.bottom).offset(16.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }
  }
}

extension ReligionPickerView: UICollectionViewDelegateFlowLayout {
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    let space = 16.adjustedH
    let itemsForLine: CGFloat = 3
    let width = ((collectionView.frame.width - (itemsForLine + 1) * space)) / itemsForLine
    let height = 49.adjustedH
    return CGSize(width: width, height: height)
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct ReligionPickerViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return ReligionPickerView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
