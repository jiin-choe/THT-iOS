//
//  MenuFactory.swift
//  MyPageInterface
//
//  Created by kangho lee on 7/24/24.
//

import Foundation

public final class MenuFactory {
  static func makeStaticSettingMenus(user: User) -> [SectionModel<MySetting.MenuItem>] {
    let supportItems: [MySetting.MenuItem] = [
      linkItem(title: "자주 묻는 질문", urlString: "https://www.notion.so/janechoi/46bf7dbf13da4ca5a2e8dc44a5fb9236?pvs=4"),
      .item(MySetting.Item(title: "문의 및 피드백 보내기"))
    ].compactMap { $0 }

    let lawItems: [MySetting.MenuItem] = [
      linkItem(title: "서비스 이용약관", urlString: "https://www.notion.so/janechoi/46bf7dbf13da4ca5a2e8dc44a5fb9236?pvs=4"),
      linkItem(title: "개인정보 처리방침", urlString: "https://www.notion.so/janechoi/46bf7dbf13da4ca5a2e8dc44a5fb9236?pvs=4"),
      linkItem(title: "위치정보 이용약관", urlString: "https://www.notion.so/janechoi/46bf7dbf13da4ca5a2e8dc44a5fb9236?pvs=4"),
      linkItem(title: "라이센스", urlString: "https://www.notion.so/janechoi/46bf7dbf13da4ca5a2e8dc44a5fb9236?pvs=4"),
      linkItem(title: "사업자 정보", urlString: "http://www.ftc.go.kr/bizCommPop.do?wrkr_no=6806400545")
    ].compactMap { $0 }

    return [
      SectionModel(
        type: .account,
        items: [
          .item(MySetting.Item(title: "연동된 SNS", content: "Google")),
        ]),
      SectionModel(
        type: .activity,
        items: [.item(MySetting.Item(title: "저장된 연락처 차단하기"))]),
      SectionModel(
        type: .location,
        items: [.item(MySetting.Item(title: "위치 설정", content: user.address))]),
      SectionModel(
        type: .privacy,
        items: [.item(MySetting.Item(title: "Private View"))]),
      SectionModel(
        type: .notification,
        items: [.item(MySetting.Item(title: "알림 설정"))]),
      SectionModel(
        type: .support,
        items: supportItems),
      SectionModel(
        type: .law,
        items: lawItems),
      SectionModel(
        type: .accoutSetting,
        items: [.item(MySetting.Item(title: "계정 설정"))]),
    ]
  }

  private static func linkItem(title: String, urlString: String) -> MySetting.MenuItem? {
    guard let url = URL(string: urlString) else { return nil }
    return .linkItem(MySetting.LinkItem(title: title, url: url))
  }
}
