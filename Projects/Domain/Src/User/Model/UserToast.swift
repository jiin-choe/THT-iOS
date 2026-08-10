//
//  UserToast.swift
//  Domain
//
//  Created by Kanghos on 1/5/25.
//

import Foundation

public enum UserSafetyCopy {
  public static let reportSuccess = "신고가 접수되었습니다.\n신고는 차단과 별도이며 운영팀 검토 후 처리됩니다."
  public static let blockSuccess = "차단되었습니다.\n서로의 추천과 프로필에서 보이지 않으며 진행 중인 채팅이 종료됩니다."
  public static let reportFailure = "신고를 접수하지 못했습니다. 다시 시도해주세요."
  public static let blockFailure = "차단하지 못했습니다. 다시 시도해주세요."
}

public enum UserToast {
  case report
  case block

  public var message: String {
    switch self {
    case .report:
      return UserSafetyCopy.reportSuccess
    case .block:
      return UserSafetyCopy.blockSuccess
    }
  }
}
