//
//  InterestEditVC.swift
//  MyPageInterface
//
//  Created by kangho lee on 7/24/24.
//

import UIKit
import DSKit

import RxSwift
import RxCocoa
import MyPageInterface
import Domain

extension Domain.EmojiType: EmojiPropertyType { }

final class InterestEditVC: BaseEmojiEditVC<InterestEditVM> {
  override var titleModel: AttributedTitleInfo {
    AttributedTitleInfo(title: "관심사를 최대 3개 선택해주세요.", targetText: "관심사")
  }
}

final class IdealEditVC: BaseEmojiEditVC<IdealEditVM> {
  override var titleModel: AttributedTitleInfo {
    AttributedTitleInfo(title: "이상형을 최대 3개 선택해주세요.", targetText: "이상형")
  }
}
