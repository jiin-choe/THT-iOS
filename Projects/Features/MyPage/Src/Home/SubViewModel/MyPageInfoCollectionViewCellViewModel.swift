//
//  MyPageInfoCollectionViewCellViewModel.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/13/24.
//

import Foundation
import DSKit
import Domain

struct MyPageInfoCollectionViewCellViewModel {
  let model: MyPageSection
  var title: String {
    model.title
  }
  var content: Any {
    switch model {
    case .birthday(let content):
      return content
    case .gender(let gender):
      return gender.title
    case .introduction(let content):
      return content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      ? "소개 추가하기"
      : content
    case .preferGender(let gender):
      return gender.title
    case .height(let height):
      return height.map { "\($0)cm" } ?? "키 추가하기"
    case .smoking(let frequency):
      return frequency?.title ?? "흡연 정보 추가하기"
    case .drinking(let frequency):
      return frequency?.title ?? "음주 정보 추가하기"
    case .religion(let religion):
      return religion?.title ?? "종교 정보 추가하기"
    case .interest(let array):
      let tags = array.map { emoji in
        TagItemViewModel(emojiCode: emoji.emojiCode, title: emoji.name)
      }
      return tags.isEmpty ? [TagItemViewModel(emojiCode: "", title: "관심사 추가하기")] : tags
    case .idealType(let array):
      let tags = array.map { emoji in
        TagItemViewModel(emojiCode: emoji.emojiCode, title: emoji.name)
      }
      return tags.isEmpty ? [TagItemViewModel(emojiCode: "", title: "이상형 추가하기")] : tags
    }
  }
  var isEditable: Bool {
    switch model {
    case .birthday, .gender: return false
    default: return true
    }
  }
}

extension MyPageInfoCollectionViewCellViewModel: Equatable {
  static func == (lhs: MyPageInfoCollectionViewCellViewModel, rhs: MyPageInfoCollectionViewCellViewModel) -> Bool {
    lhs.model.title == rhs.model.title
  }
}
