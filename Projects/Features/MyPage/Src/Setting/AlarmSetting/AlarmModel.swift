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

enum SystemNotificationPermissionState: Equatable {
  case checking
  case notDetermined
  case allowed
  case denied
}

struct SystemNotificationPermissionPresentation: Equatable {
  let title: String
  let body: String
  let actionTitle: String?
}

enum SystemNotificationPermissionPolicy {
  static func presentation(
    for state: SystemNotificationPermissionState
  ) -> SystemNotificationPermissionPresentation {
    switch state {
    case .checking:
      SystemNotificationPermissionPresentation(
        title: "기기 알림 확인 중",
        body: "현재 기기 권한을 확인하고 있어요.",
        actionTitle: nil
      )
    case .notDetermined:
      SystemNotificationPermissionPresentation(
        title: "기기 알림은 선택이에요",
        body: "원할 때만 시스템 권한을 요청해요. 허용하지 않아도 앱을 계속 사용할 수 있어요.",
        actionTitle: "기기 알림 허용"
      )
    case .allowed:
      SystemNotificationPermissionPresentation(
        title: "기기 알림 허용됨",
        body: "아래에서 받을 서비스 알림 종류를 선택할 수 있어요.",
        actionTitle: nil
      )
    case .denied:
      SystemNotificationPermissionPresentation(
        title: "기기 알림 꺼짐",
        body: "서비스 알림을 받으려면 기기 설정에서 알림을 허용해 주세요.",
        actionTitle: "기기 설정 열기"
      )
    }
  }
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
