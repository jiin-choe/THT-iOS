//
//  PhotoInputView.swift
//  SignUp
//
//  Created by Kanghos on 2024/04/18.
//

import UIKit

import DSKit

//https://stackoverflow.com/questions/28140781/how-to-edit-the-uiblureffect-intensity
class BlurEffectView: UIVisualEffectView {

    var animator = UIViewPropertyAnimator(duration: 1, curve: .linear)

    override func didMoveToSuperview() {
        guard let superview = superview else { return }
        backgroundColor = .clear
        frame = superview.bounds //Or setup constraints instead
        setupBlur()
    }

    private func setupBlur() {
        animator.stopAnimation(true)
        effect = nil

        animator.addAnimations { [weak self] in
            self?.effect = UIBlurEffect(style: .dark)
        }
        animator.fractionComplete = 0.1   //This is your blur intensity in range 0 - 1
    }

    deinit {
        animator.stopAnimation(true)
    }
}

final class PhotoInputView: TFBaseView {

  private(set) lazy var blurView: UIVisualEffectView = {
    let effect = UIBlurEffect(style: .dark)
    let visualEffectView = UIVisualEffectView(effect: effect)
    visualEffectView.alpha = 0
    return visualEffectView
  }()

  lazy var titleLabel = UILabel.setTargetBold(text: "사진을 추가해주세요.", target: "사진", font: .thtH1B, targetFont: .thtH1B)

  lazy var photoCollectionView = UICollectionView(frame: .zero, collectionViewLayout: .photoPickLayout(edge: 5))

  lazy var descriptionView = TFMultiLineDescriptionView(
    description: "먼저 보이는 대표 사진 2장만 확인할게요.\n정확한 심사와 안전한 추천을 위해 사용됩니다."
  )

  lazy var photoGuideLabel = UILabel().then {
    $0.text = "얼굴이 잘 보이는 사진일수록 첫 추천과 대화 수락률이 높아져요."
    $0.font = .thtCaption1R
    $0.textColor = DSKitAsset.Color.neutral400.color
    $0.numberOfLines = 0
  }

  // 리디자인: 상단 진행바 + 하단 풀폭 CTA (필수 마지막 단계)
  private lazy var progressBar = SignUpProgressBar(progress: SignUpProgressStep.photo)

  lazy var nextBtn = TFButton(btnTitle: "다음", initialStatus: false)

  override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral700.color

    photoCollectionView.backgroundColor = .clear

    addSubviews(
      progressBar,
      titleLabel,
      photoCollectionView,
      descriptionView,
      photoGuideLabel,
      nextBtn
    )

    addSubviews(blurView)

    progressBar.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide).offset(12.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
      $0.height.equalTo(4)
    }

    titleLabel.snp.makeConstraints {
      $0.top.equalTo(progressBar.snp.bottom).offset(40.adjustedH)
      $0.leading.trailing.equalToSuperview().inset(20.adjusted)
    }

    photoCollectionView.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(30.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(294.adjustedH)
    }

    descriptionView.snp.makeConstraints {
      $0.top.equalTo(photoCollectionView.snp.bottom).offset(10)
      $0.leading.trailing.equalTo(titleLabel)
    }

    photoGuideLabel.snp.makeConstraints {
      $0.top.equalTo(descriptionView.snp.bottom).offset(10.adjustedH)
      $0.leading.trailing.equalTo(titleLabel)
    }

    nextBtn.snp.makeConstraints {
      $0.leading.trailing.equalTo(titleLabel)
      $0.height.equalTo(52.adjustedH)
      $0.bottom.equalTo(safeAreaLayoutGuide).offset(-16.adjustedH)
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()

    blurView.frame = bounds
  }
}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct PhotoInputViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return PhotoInputView()
    }
    .previewLayout(.sizeThatFits)
  }
}
#endif
