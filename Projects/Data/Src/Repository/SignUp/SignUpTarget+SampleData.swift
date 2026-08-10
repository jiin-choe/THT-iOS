//
//  SignUpTarget+SampleData.swift
//  Data
//
//  Created by kangho lee on 5/1/24.
//

import Foundation

import Networks

import Moya

extension SignUpTarget {
  public var sampleData: Data {
    switch self {
    case .checkNickname:
      return Data(
        """
    {
      "isDuplicate": false
    }
    """.utf8)

    case .agreement:
      return Data(
      """
      [
        {
        "name":"serviceUseAgree","subject":"이용약관을 읽고, 이해했으며, 동의합니다.",
        "isRequired":true,
        "description":"",
        "detailLink":"https://legal.falling.test/service/preview-2026-08-05.1",
        "documentVersion":"preview-2026-08-05.1",
        "locale":"ko-KR",
        "effectiveAt":"2026-08-05T00:00:00Z"
        },
        {
        "name":"personalPrivacyInfoAgree",
        "subject":"개인 정보 처리 방침을 읽고, 이해했으며, 동의합니다.",
        "isRequired":true,
        "description":"",
        "detailLink":"https://legal.falling.test/privacy/preview-2026-08-05.1",
        "documentVersion":"preview-2026-08-05.1",
        "locale":"ko-KR",
        "effectiveAt":"2026-08-05T00:00:00Z"
        },
        {
        "name":"locationServiceAgree",
        "subject":"활동 지역 저장 및 추천 이용 동의",
        "isRequired":true,
        "description":"구 단위 활동 지역만 저장하고 추천에 사용합니다.",
        "detailLink":"https://legal.falling.test/location/preview-2026-08-05.1",
        "documentVersion":"preview-2026-08-05.1",
        "locale":"ko-KR",
        "effectiveAt":"2026-08-05T00:00:00Z"
        },
        {
        "name":"marketingAgree","subject":"마케팅 정보 수신 동의",
        "isRequired":false,
        "description":"폴링에서 제공하는 이벤트/혜택 등 다양한 정보를 Push 알림으로 받아보실 수 있습니다.",
        "detailLink":"https://legal.falling.test/marketing/preview-2026-08-05.1",
        "documentVersion":"preview-2026-08-05.1",
        "locale":"ko-KR",
        "effectiveAt":"2026-08-05T00:00:00Z"
        }
      ]
    """.utf8)
    }
  }
}
