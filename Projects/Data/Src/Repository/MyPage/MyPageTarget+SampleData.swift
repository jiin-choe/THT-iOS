//
//  MyPageTarget+SampleData.swift
//  Data
//
//  Created by Kanghos on 6/6/24.
//

import Foundation

import Networks

import Moya

extension MyPageTarget {
  public var sampleData: Data {
    switch self {

    case .updateUserContacts, .fetchUserContacts:
      return Data("""
      {
        "count": 1
      }
      """.utf8)

    case .user:
      return Data("""
      {
        "prefer_gender": "FEMALE",
        "username": "FallingPreview",
        "userUuid": "00000000-0000-4000-8000-000000000001",
        "age": 24,
        "introduction": "합성 미리보기 프로필입니다.",
        "address": "서울특별시 마포구",
        "phoneNumber": "01000000000",
        "email": "preview-user@falling.invalid",
        "gender": "MALE",
        "tall": 170,
        "smoking": "NONE",
        "birthDay": "2002-01-01",
        "drinking": "FREQUENTLY",
        "religion": "BUDDHISM",
        "idealTypeList": [
          {
            "idx": 13,
            "name": "활발한",
            "emojiCode": "U+1F606"
          },
          {
            "idx": 15,
            "name": "적극적인",
            "emojiCode": "U+1F609"
          },
          {
            "idx": 17,
            "name": "말이 통하는",
            "emojiCode": "U+1F4AC"
          }
        ],
        "interestsList": [
          {
            "idx": 1,
            "name": "게임",
            "emojiCode": "U+1F3AE"
          },
          {
            "idx": 4,
            "name": "언어공부",
            "emojiCode": "U+1F1F0"
          },
          {
            "idx": 7,
            "name": "전시 관람",
            "emojiCode": "U+1F4F8"
          }
        ],
        "userProfilePhotos": [
          {
            "url": "test.jpg",
            "priority": 1
          },
          {
            "url": "test2.jpg",
            "priority": 2
          }
        ],
        "userAgreements": {
          "serviceUseAgree": true,
          "personalPrivacyInfoAgree": true,
          "locationServiceAgree": false,
          "marketingAgree": true
        }
      }
      """.utf8)
    case .profileCompletion:
      return Data(
        """
        {
          "score": 57,
          "discoveryEligible": true,
          "missingFields": ["height", "smoking", "religion"],
          "nextBestActions": []
        }
        """.utf8
      )
    case .fetchAlarmSetting:
      return Data(
        """
        {
          "marketingAlarm": false,
          "newMatchSuccessAlarm": true,
          "likeMeAlarm": true,
          "newConversationAlarm": true,
          "talkAlarm": true
        }
        """.utf8
      )
    case .fetchAgreementCatalog:
      return Data(
        """
        [
          {
            "name": "marketingAgree",
            "subject": "마케팅 정보 수신 동의",
            "isRequired": false,
            "description": "혜택과 이벤트 안내를 받을 수 있습니다.",
            "detailLink": "https://legal.example.test/marketing/preview-2026-08-10.1",
            "documentVersion": "preview-2026-08-10.1",
            "locale": "ko-KR",
            "effectiveAt": "2026-08-10T00:00:00Z"
          }
        ]
        """.utf8
      )
    case .updateAlarmSetting: return Data("".utf8)
    case .updateMarketingConsent: return Data("".utf8)
    case .location(_): return Data("".utf8)
    case .withdrawal: return Data("".utf8)
    default: return Data("".utf8)
    }
  }
}
