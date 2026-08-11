//
//  MyPageTarget.swift
//  Data
//
//  Created by SeungMin on 1/16/24.
//

import Foundation

import Domain
import Networks

import Moya

public enum MyPageTarget {
  case fetchUserContacts
  case user
  case profileCompletion
  case fetchAlarmSetting
  case fetchAgreementCatalog
  case updateUserContacts([ContactType])
  case updateAlarmSetting(UserAlarmAgreementModifyRequest)
  case updateMarketingConsent(UserAgreementUpdateRequest)
  case updateDeviceToken(deviceKey: String)
  case withdrawal(reason: String, feedback: String)
  case logout

  case idealType([Int])
  case interests([Int])

  case introduction(String)
  case location(LocationReq)
  case profilePhoto([UserProfilePhoto])
  case height(Int?)
  case smoking(Frequency?)
  case drinking(Frequency?)
  case religion(Religion?)

  // MARK: Path
  case nickname(String)
  case email(String)
  case phoneNumber(String)
  case preferGender(String)
  
  case inquiry(email: String?, content: String, isEmailAgree: Bool)
}

extension MyPageTarget: BaseTargetType {
  public var path: String {
    switch self {
    case .user:
      return "user"
    case .profileCompletion:
      return "user/profile-completion"
    case .updateUserContacts, .fetchUserContacts:
      return "user/friend-contact-list"
    case .fetchAlarmSetting, .updateAlarmSetting:
      return "user/alarm-agreement"
    case .fetchAgreementCatalog:
      return "users/join/agreements/main-category"
    case .updateMarketingConsent:
      return "user/agreement"
    case .withdrawal:
      return "user/account-withdrawal"
    case .logout:
      return "user/logout"
    case .updateDeviceToken:
      return "user/device-key"

    case .idealType:
      return "user/ideal-type"
    case .interests:
      return "user/interests"

    case .introduction:
      return "user/introduction"
    case .location:
      return "user/location"
    case .profilePhoto:
      return "user/profile-photo"
    case .height:
      return "user/height"
    case .smoking:
      return "user/smoking"
    case .drinking:
      return "user/drinking"
    case .religion:
      return "user/religion"

    case .nickname(let name):
      return "user/name/\(name)"
    case .email(let email):
      return "user/email/\(email)"
    case .phoneNumber(let phoneNumber):
      return "user/phone-number/\(phoneNumber)"
    case .preferGender(let gender):
      return "user/preferred-gender/\(gender)"
    case .inquiry:
      return "user/inquiry"
    }
  }
  
  public var method: Moya.Method {
    switch self {
    case .user, .profileCompletion, .fetchUserContacts, .fetchAlarmSetting, .fetchAgreementCatalog:
      return .get
    case .updateAlarmSetting, .updateMarketingConsent, .location, .introduction, .profilePhoto, .height, .smoking, .drinking, .religion, .nickname, .email, .phoneNumber, .preferGender, .updateDeviceToken:
      return .patch
    case .updateUserContacts, .logout, .inquiry:
      return .post
    case .withdrawal:
      return .delete
    case .idealType, .interests:
      return .put
    }
  }
  
  public var task: Moya.Task {
    switch self {
    case let .withdrawal(reason, feedback):
      return .requestJSONEncodable(
        AccountWithdrawalRequest(reason: reason, feedback: feedback)
      )
    case .fetchUserContacts, .user, .profileCompletion, .fetchAlarmSetting, .fetchAgreementCatalog: return .requestPlain
    case .updateUserContacts(let contacts):
      return .requestJSONEncodable(contacts)
    case .updateAlarmSetting(let request):
      return .requestJSONEncodable(request)
    case .updateMarketingConsent(let request):
      return .requestJSONEncodable(request)
    case let .location(location):
      return .requestJSONEncodable(location)
    case let .introduction(introduction): return
        .requestJSONEncodable(IntroductionReq(introduction: introduction))
    case .updateDeviceToken(let deviceKey):
      return .requestParameters(parameters: ["deviceKey": deviceKey], encoding: JSONEncoding.default)
    case let .idealType(emojies):
      return .requestParameters(parameters: ["idealTypeList": emojies], encoding: JSONEncoding.default)
    case let .interests(emojies):
      return .requestParameters(parameters: ["interestList": emojies], encoding: JSONEncoding.default)
    case let .profilePhoto(photos):
      return .requestJSONEncodable(PhotoReq(photos))
    case let .height(height):
      return .requestJSONEncodable(NullableProfileValueRequest(key: "height", value: height))
    case let .smoking(smoking):
      return .requestJSONEncodable(NullableProfileValueRequest(key: "smoking", value: smoking))
    case let .drinking(drinking):
      return .requestJSONEncodable(NullableProfileValueRequest(key: "drinking", value: drinking))
    case let .religion(religion):
      return .requestJSONEncodable(NullableProfileValueRequest(key: "religion", value: religion))
    case .nickname, .phoneNumber, .email, .preferGender, .logout:
      return .requestPlain
    case let .inquiry(email, content, isEmailAgree):
      return .requestJSONEncodable(
        InquiryReq(userEmail: email, contents: content, isEmailAgree: isEmailAgree)
      )
    }
  }
}

private struct NullableProfileValueRequest<Value: Encodable>: Encodable {
  let key: String
  let value: Value?

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: DynamicCodingKey.self)
    let codingKey = DynamicCodingKey(stringValue: key)
    if let value {
      try container.encode(value, forKey: codingKey)
    } else {
      try container.encodeNil(forKey: codingKey)
    }
  }
}

private struct DynamicCodingKey: CodingKey {
  let stringValue: String
  let intValue: Int? = nil

  init(stringValue: String) {
    self.stringValue = stringValue
  }

  init?(intValue: Int) {
    return nil
  }
}

struct IntroductionReq: Codable {
  let introduction: String
}

private struct InquiryReq: Encodable {
  let userEmail: String?
  let contents: String
  let isEmailAgree: Bool
}

struct PhotoReq: Encodable {
  let userProfilePhotoList: [UserProfilePhoto.Req]

  init(_ userProfilePhotoList: [UserProfilePhoto]) {
    self.userProfilePhotoList = userProfilePhotoList.map { .init(url: $0.url, priority: $0.priority) }
  }
}

public struct UserAlarmAgreementModifyRequest: Encodable {
  let marketingAlarm: Bool
  let newMatchSuccessAlarm: Bool
  let likeMeAlarm: Bool
  let newConversationAlarm: Bool
  let talkAlarm: Bool

  init(
    serviceSetting: AlarmSetting,
    currentMarketingAgreement: Bool
  ) {
    marketingAlarm = currentMarketingAgreement
    newMatchSuccessAlarm = serviceSetting.isEnabled(.newMatchSuccessAlarm)
    likeMeAlarm = serviceSetting.isEnabled(.likeMeAlarm)
    newConversationAlarm = serviceSetting.isEnabled(.newConversationAlarm)
    talkAlarm = serviceSetting.isEnabled(.talkAlarm)
  }
}

public struct UserAgreementUpdateRequest: Encodable {
  let agreementName: String
  let value: Bool
  let documentVersion: String
  let locale: String
  let mutationId: String

  init(_ update: MarketingConsentUpdate) {
    agreementName = MarketingConsentDocument.agreementName
    value = update.isAgreed
    documentVersion = update.documentVersion
    locale = update.locale
    mutationId = update.mutationID
  }
}
