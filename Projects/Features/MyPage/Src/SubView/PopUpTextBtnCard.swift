//
//  PopUpTextBtnCard.swift
//  MyPage
//
//  Created by Kanghos on 7/21/24.
//

import UIKit

import DSKit

public class TFPopUpTextBtnCard: TFBaseView {
  private let title: String
  private let descText: String
  private let btnTitle: String

  private lazy var container = UIView()
  private lazy var scrollView = UIScrollView().then {
    $0.showsVerticalScrollIndicator = false
    $0.alwaysBounceVertical = true
  }
  private lazy var contentStack = UIStackView(arrangedSubviews: [
    imageView,
    titleLabel,
    descLabel
  ]).then {
    $0.axis = .vertical
    $0.alignment = .fill
    $0.spacing = 0
  }
  public private(set) lazy var imageView = UIImageView().then {
    $0.image = DSKitAsset.Bx.eventWin.image
    $0.contentMode = .scaleAspectFit
  }

  public private(set) lazy var titleLabel = UILabel().then {
    $0.text = title
    $0.font = UIFontMetrics(forTextStyle: .title2).scaledFont(
      for: .thtH2B,
      maximumPointSize: 34
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
  }

  public private(set) lazy var descLabel = UILabel().then {
    $0.text = descText
    $0.font = UIFontMetrics(forTextStyle: .body).scaledFont(
      for: .thtEx1M,
      maximumPointSize: 24
    )
    $0.adjustsFontForContentSizeCategory = true
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.textAlignment = .center
    $0.numberOfLines = 0
  }

  public private(set) lazy var backBtn = TFTextButton(title: btnTitle).then {
    $0.makeView(title: btnTitle, color: DSKitAsset.Color.primary500.color)
  }

  public override func makeUI() {
    self.backgroundColor = DSKitAsset.Color.neutral600.color
    self.layer.masksToBounds = true
    self.layer.cornerRadius = 12

    addSubview(container)

    container.addSubviews(scrollView, backBtn)
    scrollView.addSubview(contentStack)

    container.snp.makeConstraints {
      $0.top.bottom.equalToSuperview().inset(30)
      $0.leading.trailing.equalToSuperview().inset(24)
    }

    scrollView.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(backBtn.snp.top).offset(-12)
    }

    contentStack.snp.makeConstraints {
      $0.edges.equalTo(scrollView.contentLayoutGuide)
      $0.width.equalTo(scrollView.frameLayoutGuide)
    }

    imageView.snp.makeConstraints {
      $0.height.equalTo(180).priority(.high)
    }

    contentStack.setCustomSpacing(24, after: imageView)
    contentStack.setCustomSpacing(8, after: titleLabel)

    backBtn.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(48)
      $0.bottom.equalToSuperview()
    }

    updateAccessibilityLayout()
    registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) {
      (view: TFPopUpTextBtnCard, _: UITraitCollection) in
      view.updateAccessibilityLayout()
    }
  }
  public init(title: String, description: String, btnTitle: String) {
    self.title = title
    self.btnTitle = btnTitle
    self.descText = description
    super.init(frame: .zero)
    makeUI()
  }

  public func setDescription(_ description: String) {
    descLabel.text = description
  }

  private func updateAccessibilityLayout() {
    imageView.isHidden = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
  }

}

#if canImport(SwiftUI) && DEBUG
import SwiftUI

struct PopUpTextBtnViewPreview: PreviewProvider {

  static var previews: some SwiftUI.View {
    UIViewPreview {
      return TFPopUpTextBtnCard(title: "문의하기 완료", description: "답변에는 하루 정도의 시간이 걸릴 수 있어요.\n답변이 안온다면, 스팸 메일함을 확인해주세요."
, btnTitle: "돌아가기")
    }
    .frame(width: 310, height: 450)
    .previewLayout(.sizeThatFits)
  }
}
#endif
