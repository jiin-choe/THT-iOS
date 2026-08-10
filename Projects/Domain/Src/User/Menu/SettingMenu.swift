//
//  SettingMenu.swift
//  MyPageInterface
//
//  Created by kangho lee on 7/24/24.
//

import Foundation

public struct SectionModel<ItemType> where ItemType: MenuType {
  public typealias Item = ItemType
  public let type: MySetting.Section
  public let items: [Item]
  
  public init(type: MySetting.Section, items: [Item]) {
    self.type = type
    self.items = items
  }
}

public protocol MenuType {
  var title: String { get }
  var content: String? { get }
}

public enum MySetting {
  public enum Section: Int, CaseIterable {
    case banner
    case account
    case activity
    case location
    case privacy
    case notification
    case support
    case law
    case accoutSetting

    public var header: String? {
      switch self {
      case .banner: return nil
      case .account:
        return "계정"
      case .activity:
        return "활동"
      case .location:
        return "위치"
      case .privacy:
        return "개인정보 보호"
      case .notification:
        return "알림"
      case .support:
        return "지원"
      case .law:
        return "법률"
      case .accoutSetting:
        return "계정 설정"
      }
    }

    public var footer: String? {
      switch self {
      case .activity:
        return "연락처는 지인 노출을 줄이는 용도로만 사용돼요.\n차단한 연락처와는 서로 추천되지 않습니다."
      case .location:
        return "위치는 가까운 무디를 추천하는 데 사용돼요.\n언제든 현재 위치 기준으로 다시 업데이트할 수 있습니다."
      case .privacy:
        return "Private View 설정은 이 기기에만 저장되며 서버로 전송되지 않아요."
      case .support:
        return "불편한 대화나 프로필은 신고/차단으로 바로 숨길 수 있어요.\n문의 답변은 등록된 이메일로 안내됩니다."
      case .law:
        return "개인정보, 위치정보, 결제 고지 등 런칭 전 필수 문서를 확인할 수 있어요."
      case .accoutSetting:
        return "로그아웃과 계정 탈퇴는 여기에서 관리합니다."
      default: return nil
      }
    }
  }

  public struct Item: Hashable, MenuType {
    public let title: String
    public let content: String?
    public let identifier = UUID()

    public func hash(into hasher: inout Hasher) {
      hasher.combine(identifier)
    }

    public init(title: String, content: String? = nil) {
      self.title = title
      self.content = content
    }
  }

  public struct LinkItem: Hashable, MenuType {
    public let title: String
    public let content: String?
    public let url: URL
    public let identifier = UUID()

    public func hash(into hasher: inout Hasher) {
      hasher.combine(identifier)
    }

    public init(title: String, content: String? = nil, url: URL) {
      self.title = title
      self.content = content
      self.url = url
    }
  }

  public enum MenuItem: MenuType, Hashable {
    case item(Item)
    case linkItem(LinkItem)

    public var title: String {
      switch self {
      case .item(let item):
        return item.title
      case .linkItem(let item):
        return item.title
      }
    }

    public var content: String? {
      switch self {
      case .item(let item):
        return item.content
      case .linkItem(let item):
        return item.content
      }
    }

    public var identifier: UUID {
      switch self {
      case .item(let item):
        return item.identifier
      case .linkItem(let item):
        return item.identifier
      }
    }

    public var url: URL? {
      switch self {
      case .linkItem(let item):
        return item.url
      default:
        return nil
      }
    }

    public func hash(into hasher: inout Hasher) {
      hasher.combine(identifier)
    }
  }
}
