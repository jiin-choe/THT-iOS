//
//  AlarmSetting.swift
//  Domain
//
//  Created by Kanghos on 6/16/24.
//

import Foundation

public enum ServiceAlarmType: String, CaseIterable, Codable {
  case newMatchSuccessAlarm
  case likeMeAlarm
  case newConversationAlarm
  case talkAlarm
}

public struct AlarmSetting: Codable, Equatable {
  public var serviceSettings: [ServiceAlarmType: Bool]
  public let marketingAgreement: Bool
  public var lastUpdated: Date?

  public init(
    serviceSettings: [ServiceAlarmType: Bool],
    marketingAgreement: Bool,
    lastUpdated: Date?
  ) {
    self.serviceSettings = Dictionary(
      uniqueKeysWithValues: ServiceAlarmType.allCases.map {
        ($0, serviceSettings[$0] ?? false)
      }
    )
    self.marketingAgreement = marketingAgreement
    self.lastUpdated = lastUpdated
  }

  public func isEnabled(_ type: ServiceAlarmType) -> Bool {
    serviceSettings[type] ?? false
  }

  public func updating(_ type: ServiceAlarmType, isEnabled: Bool) -> AlarmSetting {
    var updated = self
    updated.serviceSettings[type] = isEnabled
    return updated
  }
}

public enum AlarmSettingFactory {
  public static func createDefaultAlarmSetting() -> AlarmSetting {
    AlarmSetting(
      serviceSettings: Dictionary(
        uniqueKeysWithValues: ServiceAlarmType.allCases.map { ($0, true) }
      ),
      marketingAgreement: false,
      lastUpdated: nil
    )
  }
}
