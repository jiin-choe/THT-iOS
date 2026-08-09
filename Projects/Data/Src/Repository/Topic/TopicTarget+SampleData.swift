//
//  TopicTarget+SampleData.swift
//  Data
//
//  Created by Kanghos on 1/6/25.
//  Copyright © 2025 THT. All rights reserved.
//

import Foundation

import Moya
import Domain

extension TopicTarget {
  public var sampleData: Data {
    switch self {
    case .talkKeyword:
      return Data("""
[
  {
    "idx": 1,
    "keyword": "talk keyword",
    "keywordImgIdx": 2
  },
  {
    "idx": 1,
    "keyword": "talk keyword",
    "keywordImgIdx": 2
  },
  {
    "idx": 1,
    "keyword": "talk keyword",
    "keywordImgIdx": 2
  }
]
""".utf8)
    case .checkDailyTopic:
      return Data("""
{
  "isChoose": false
}
""".utf8)
    case .dailyKeyword:
      // 만료시각을 항상 미래(약 14시간 뒤)로 잡아 타이머가 실제로 카운트다운되도록 한다
      let expire = Int(Date().timeIntervalSince1970) + 14 * 3600 + 19 * 60
      return Data("""
{
  "expirationUnixTime": \(expire),
  "type": "fourChoice",
  "introduction": "오늘 나는 너랑...",
  "fallingTopicList": [
    {
      "idx": 1,
      "keyword": "휴식",
      "keywordIdx": 1,
      "keywordImgUrl": "http://127.0.0.1:8123/icons/Frame184741.png",
      "talkIssue": "좋았던 *여행*에 대해 이야기하고싶어"
    },
    {
      "idx": 2,
      "keyword": "추억",
      "keywordIdx": 2,
      "keywordImgUrl": "http://127.0.0.1:8123/icons/Frame184751.png",
      "talkIssue": "가장 좋아하는 *음식*에 대해서 대화하고싶어"
    },
    {
      "idx": 3,
      "keyword": "취미",
      "keywordIdx": 3,
      "keywordImgUrl": "http://127.0.0.1:8123/icons/Frame184734.png",
      "talkIssue": "*예술공연*에 관련한 이야기를 하고싶어"
    },
    {
      "idx": 4,
      "keyword": "연애",
      "keywordIdx": 4,
      "keywordImgUrl": "http://127.0.0.1:8123/icons/Frame184715.png",
      "talkIssue": "가장 기억에 남은 *유머*에 대해 대화하고 싶어"
    }
  ]
}
""".utf8)
    case .choice:
      return Data()
    }
  }
}
