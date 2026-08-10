//
//  AlarmModel.swift
//  MyPage
//
//  Created by Kanghos on 6/16/24.
//

import Domain
import Foundation

enum AlarmSettingLoadState: Equatable {
  case loading
  case loaded
  case error(String)
}

struct AlarmSettingCellViewModel {
  let type: ServiceAlarmType
  let title: String
  let secondaryTitle: String
  let isOn: Bool
}

extension ServiceAlarmType {
  var alarmTitle: String {
    switch self {
    case .newMatchSuccessAlarm:
      return "새로운 매치"
    case .likeMeAlarm:
      return "나를 좋아요"
    case .newConversationAlarm:
      return "새로운 대화"
    case .talkAlarm:
      return "기존 대화"
    }
  }

  var alarmDescription: String {
    switch self {
    case .newMatchSuccessAlarm:
      return "새로운 매치가 생기면 알려드려요."
    case .likeMeAlarm:
      return "새로운 좋아요가 도착하면 알려드려요."
    case .newConversationAlarm:
      return "처음 받은 대화 메시지를 알려드려요."
    case .talkAlarm:
      return "이어지는 대화 메시지를 알려드려요."
    }
  }
}
